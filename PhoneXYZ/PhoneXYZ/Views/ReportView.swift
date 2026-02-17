//
//  ReportView.swift
//  PhoneXYZ
//
//  Created by Lindsey Kartvedt on 2/16/26.
//

import SwiftUI
import SwiftData

struct ReportView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @AppStorage("user_phone_number") private var savedUserPhone: String = ""

    @State private var report = ScamReport()
    @State private var showOptional = false
    @State private var showSafari = false
    @State private var showThanks = false

    let prefilledCalledFrom: String?

    private let dncURL = URL(string: "https://donotcall.gov/report.html")!

    init(prefilledCalledFrom: String?) {
        self.prefilledCalledFrom = prefilledCalledFrom
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {

                    Text("Report a Scam Caller")
                        .font(.title2).bold()

                    groupBox {
                        labeledField("Your phone number", placeholder: "Example: +13105551234", text: $report.userPhoneNumber)
                        labeledField("Phone number that called", placeholder: "Example: +14155551234", text: $report.calledFromNumber)

                        DatePicker("When did you receive it?",
                                   selection: $report.receivedAt,
                                   displayedComponents: [.date, .hourAndMinute])
                            .font(.system(size: 20))

                        Toggle("Robocall / recorded message", isOn: $report.wasRobocallOrRecorded)
                            .font(.system(size: 20))

                        Picker("Type", selection: $report.contactMethod) {
                            ForEach(ScamReport.ContactMethod.allCases, id: \.self) { m in
                                Text(m.rawValue).tag(m)
                            }
                        }
                        .font(.system(size: 20))
                        .pickerStyle(.segmented)
                    }

                    Button {
                        withAnimation(.easeInOut) { showOptional.toggle() }
                    } label: {
                        Text(showOptional ? "Hide Optional Details" : "Add Optional Details")
                            .font(.title3)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.bordered)

                    if showOptional {
                        groupBox {
                            Text("Notes (optional)")
                                .font(.system(size: 20, weight: .semibold))
                            TextEditor(text: $report.notes)
                                .frame(height: 120)
                                .font(.system(size: 18))
                                .padding(8)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(.quaternary))
                        }
                    }

                    Divider().padding(.vertical, 6)

                    Text("Next step")
                        .font(.title2).bold()

                    Text("We’ll open the official DoNotCall.gov form so you can submit the complaint.")
                        .font(.title3)
                        .foregroundStyle(.secondary)

                    Button {
                        showSafari = true
                    } label: {
                        Text("Open Official Complaint Form")
                            .font(.system(size: 24, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(report.calledFromNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                    Button {
                        showThanks = true
                        saveDefaults()
                        logReportRecord()
                    } label: {
                        Text("I Submitted the Report")
                            .font(.title3)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.bordered)

                    if showThanks {
                        groupBox {
                            Text("Your Report Has Been Accepted")
                                .font(.title2).bold()
                            Text("You are a hero for reporting this incident. Do not call complaints are entered into a secure database used by law enforcement. While the FTC does not resolve individual consumer problems, your complaint helps investigations and could lead to action.")
                                .font(.title3)
                        }

                        Button {
                            dismiss()
                        } label: {
                            Text("Back to Home")
                                .font(.system(size: 22, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.borderedProminent)
                    }

                    Spacer(minLength: 30)
                }
                .padding(20)
            }
            .navigationTitle("Report")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showSafari) {
                SafariView(url: dncURL)
                    .ignoresSafeArea()
            }
            .onAppear {
                if report.userPhoneNumber.isEmpty, !savedUserPhone.isEmpty {
                    report.userPhoneNumber = savedUserPhone
                }

                if report.calledFromNumber.isEmpty, let prefilledCalledFrom {
                    report.calledFromNumber = prefilledCalledFrom
                }
            }
        }
    }

    private func saveDefaults() {
        let trimmed = report.userPhoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            savedUserPhone = trimmed
        }
    }

    private func logReportRecord() {
        let called = report.calledFromNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !called.isEmpty else { return }

        let record = ScamReportRecord(
            calledFromNumber: called,
            receivedAt: report.receivedAt,
            wasRobocallOrRecorded: report.wasRobocallOrRecorded,
            contactMethodRaw: report.contactMethod.rawValue,
            notes: report.notes
        )
        modelContext.insert(record)
        // SwiftData autosaves; no need to explicitly save in most cases
    }

    @ViewBuilder
    private func groupBox(@ViewBuilder _ content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 12, content: content)
            .padding(16)
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private func labeledField(_ title: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 20, weight: .semibold))
            TextField(placeholder, text: text)
                .keyboardType(.phonePad)
                .font(.system(size: 22))
                .padding(12)
                .background(.background)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}
