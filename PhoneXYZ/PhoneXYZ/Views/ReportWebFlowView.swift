//
//  ReportWebFlowView.swift
//  PhoneXYZ
//
//  Created by Lindsey Kartvedt on 2/16/26.
//

import SwiftUI
import SwiftData

struct ReportWebFlowView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState

    enum PresentationContext {
        case reportTab        // never dismiss; stay on tab
        case modalFromLookup  // dismiss back to lookup when finished
    }

    let calledFromNumber: String?
    let context: PresentationContext

    @State private var didAutoOpen = false

    @State private var showSafari = false
    @State private var showConfirm = false

    @State private var showHero = false
    @State private var heroMessage: String = ""


    private let dncURL = URL(string: "https://donotcall.gov/report.html")!

    init(calledFromNumber: String?, context: PresentationContext) {
        self.calledFromNumber = calledFromNumber
        self.context = context
    }

    var body: some View {
        VStack(spacing: 12) {
            Text("report_header")
                .font(.title2).bold()

            Text("Tap below to open the official complaint form.")
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if let calledFromNumber, !calledFromNumber.isEmpty {
                Text("Number: \(calledFromNumber)")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button {
                showSafari = true
            } label: {
                Text("Open Report Form")
                    .font(.system(size: 22, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 6)
            
            if showHero {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Your Report Has Been Accepted")
                        .font(.title2).bold()

                    Text(heroMessage)
                        .font(.title3)
                        .foregroundStyle(.secondary)

                    Button {
                        if context == .modalFromLookup {
                            appState.selectedTab = .impact
                            dismiss()
                        } else {
                            showHero = false
                            heroMessage = ""
                        }
                    } label: {
                        Text("Done")
                            .font(.system(size: 22, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(16)
                .background(.thinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .padding(.top, 10)
            }
        }
        .padding(20)
        .fullScreenCover(isPresented: $showSafari) {
            SafariView(url: dncURL) {
                // User tapped Done/X
                showSafari = false

                // Present confirm AFTER Safari finishes dismissing
                DispatchQueue.main.async {
                    showConfirm = true
                }
            }
            .ignoresSafeArea()
        }
        .sheet(isPresented: $showConfirm) {
            ReportConfirmSheet(
                number: calledFromNumber,
                onSubmitted: {
                    showConfirm = false
                    logIfPossible()
                    showHeroMessage()

                    // If launched from lookup, we still show hero here,
                    // but we only dismiss when user taps Done.
                },
                onNotYet: {
                    showConfirm = false

                    // If from lookup and they didn't submit, just dismiss back immediately.
                    if context == .modalFromLookup {
                        DispatchQueue.main.async { dismiss() }
                    }
                    // If on Report tab, stay put.
                }
            )
            .presentationDetents([.medium])
        }
        .onAppear {
            guard context == .reportTab else { return }   // only auto-open on report tab
            guard !didAutoOpen else { return }
            didAutoOpen = true
            showSafari = true
        }
    }
    
    private func showHeroMessage() {
        let numberText = calledFromNumber ?? "that phone number"

        heroMessage = String(
            format: NSLocalizedString("hero_message", comment: ""),
            numberText
        )

        showHero = true
    }

    private func logIfPossible() {
        guard let n = calledFromNumber?.trimmingCharacters(in: .whitespacesAndNewlines),
              !n.isEmpty else { return }

        let record = ScamReportRecord(
            calledFromNumber: n,
            receivedAt: Date(),
            wasRobocallOrRecorded: false,
            contactMethodRaw: "Unknown",
            notes: ""
        )
        modelContext.insert(record)
    }
}

private struct ReportConfirmSheet: View {
    @Environment(\.dismiss) private var dismiss

    let number: String?
    let onSubmitted: () -> Void
    let onNotYet: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .bold))
                        .padding(10)
                }
            }

            Text("confirm_report_question")
                .font(.title2).bold()

            if let number, !number.isEmpty {
                Text("Reported number: \(number)")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            } else {
                Text("If you reported a number from Lookup, we’ll track it for you.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                onSubmitted()
                dismiss()
            } label: {
                Text("yes_submitted")
                    .font(.system(size: 22, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)

            Button {
                onNotYet()
                dismiss()
            } label: {
                Text("no_submitted")
                    .font(.title3)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.bordered)
        }
        .padding(20)
    }
}
