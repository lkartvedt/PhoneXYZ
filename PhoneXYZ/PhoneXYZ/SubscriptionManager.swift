//
//  SubscriptionManager.swift
//  PhoneXYZ
//
//  Created by Lindsey Kartvedt on 2/16/26.
//

import Foundation
import StoreKit
import Combine

@MainActor
final class SubscriptionManager: ObservableObject {

    static let monthlyID = "phoneXYZ_monthly_subscription"
    static let yearlyID  = "phoneXYZ_yearly_subscription"
    static let allProductIDs = [monthlyID, yearlyID]

    @Published private(set) var products: [Product] = []
    @Published private(set) var hasActiveSubscription: Bool = false
    @Published private(set) var isLoading: Bool = true
    @Published var lastErrorMessage: String? = nil

    private var updatesTask: Task<Void, Never>? = nil

    init() { }

    func start() {
        updatesTask?.cancel()
        updatesTask = Task { [weak self] in
            guard let self else { return }
            await self.refresh()
            for await _ in Transaction.updates {
                await self.refresh()
            }
        }
    }

    func refresh() async {
        isLoading = true
        defer { isLoading = false }

        print("Refreshing products…")
        print("Requesting IDs:", Self.allProductIDs)
        print("Bundle ID:", Bundle.main.bundleIdentifier ?? "nil")

        do {
            let loaded = try await Product.products(for: Self.allProductIDs)

            print("StoreKit returned products:", loaded.map { $0.id })

            self.products = loaded.sorted { a, b in
                let aYearly = a.id == Self.yearlyID
                let bYearly = b.id == Self.yearlyID
                if aYearly != bYearly { return aYearly && !bYearly }
                return a.displayPrice < b.displayPrice
            }

            self.hasActiveSubscription = await self.isEntitledToAnyPlan()
            print("Active subscription:", hasActiveSubscription)

            self.lastErrorMessage = nil

        } catch {
            print("StoreKit error loading products:", error)
            self.lastErrorMessage = "Couldn’t load subscription options. Please try again."
        }
    }


    func purchase(_ product: Product) async {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await transaction.finish()
                await refresh()

            case .userCancelled, .pending:
                break

            @unknown default:
                break
            }
        } catch {
            lastErrorMessage = "Purchase failed. Please try again."
        }
    }

    func restore() async {
        do {
            try await AppStore.sync()
            await refresh()
        } catch {
            lastErrorMessage = "Couldn’t restore purchases."
        }
    }

    // MARK: - Entitlements

    private func isEntitledToAnyPlan() async -> Bool {
        for await result in Transaction.currentEntitlements {
            guard let tx = try? checkVerified(result) else { continue }

            guard Self.allProductIDs.contains(tx.productID) else { continue }
            guard tx.revocationDate == nil else { continue }

            // For subscriptions, expirationDate exists; but keep safe default.
            let expiry = tx.expirationDate ?? .distantFuture
            if expiry > Date() {
                return true
            }
        }
        return false
    }

    // MARK: - Verification

    private enum VerificationError: Error { case failed }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw VerificationError.failed
        case .verified(let signed):
            return signed
        }
    }
}
