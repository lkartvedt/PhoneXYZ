//
//  PaywallView.swift
//  PhoneXYZ
//
//  Created by Lindsey Kartvedt on 2/16/26.
//

import SwiftUI
import StoreKit

struct PaywallView: View {
    @EnvironmentObject private var sub: SubscriptionManager

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {

                    Text("PhoneXYZ")
                        .font(.system(size: 40, weight: .bold))
                        .padding(.top, 8)

                    Text("Know who’s calling.")
                        .font(.title2)

                    VStack(alignment: .leading, spacing: 10) {
                        Label("See carrier + line type", systemImage: "antenna.radiowaves.left.and.right")
                        Label("See location (when available)", systemImage: "mappin.and.ellipse")
                        Label("Report scam callers easily", systemImage: "exclamationmark.triangle")
                    }
                    .font(.title3)

                    Divider().padding(.vertical, 6)

                    Text("Start with a 7-day limited trial")
                        .font(.title2).bold()

                    Text("Cancel anytime in Settings → Apple ID → Subscriptions.")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if let msg = sub.lastErrorMessage {
                        Text(msg)
                            .font(.title3)
                            .foregroundStyle(.red)
                    }
                    
                    if sub.products.isEmpty {
                        VStack(spacing: 12) {
                            Button("Yearly — $44.99") { }
                                .font(.system(size: 24, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(.blue.opacity(0.2))
                                .clipShape(RoundedRectangle(cornerRadius: 12))

                            Button("Monthly — $4.99") { }
                                .font(.system(size: 24, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(.blue.opacity(0.2))
                                .clipShape(RoundedRectangle(cornerRadius: 12))

                        }
                    } else {
                        // Prefer Yearly first if present (manager sorts it)
                        ForEach(sub.products, id: \.id) { p in
                            Button {
                                Task { await sub.purchase(p) }
                            } label: {
                                VStack(spacing: 6) {
                                    Text(buttonTitle(for: p))
                                        .font(.system(size: 24, weight: .bold))
                                        .frame(maxWidth: .infinity, alignment: .center)

                                    Text("7-day limited trial, then \(p.displayPrice)")
                                        .font(.title3)
                                        .foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                    
                    Text("Yearly plan offers the best value at just $3.75 per month.")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, alignment: .center)


                    Button {
                        Task { await sub.restore() }
                    } label: {
                        Text("Restore Purchase")
                            .font(.title3)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.bordered)
                    .padding(.top, 6)

                    Spacer(minLength: 10)
                }
                .padding(20)
            }
            .navigationTitle("Welcome")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func buttonTitle(for product: Product) -> String {
        switch product.id {
        case SubscriptionManager.yearlyID:
            return "Yearly — \(product.displayPrice)"
        case SubscriptionManager.monthlyID:
            return "Monthly — \(product.displayPrice)"
        default:
            return "Continue — \(product.displayPrice)"
        }
    }
}
