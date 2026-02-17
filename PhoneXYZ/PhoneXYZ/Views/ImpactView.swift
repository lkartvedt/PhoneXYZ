//
//  ImpactView.swift
//  PhoneXYZ
//
//  Created by Lindsey Kartvedt on 2/16/26.
//


import SwiftUI
import SwiftData

struct ImpactView: View {
    @Query(sort: \ScamReportRecord.createdAt, order: .reverse) private var records: [ScamReportRecord]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("You’ve helped protect others.")
                            .font(.title2).bold()

                        Text("Total reports filed: \(records.count)")
                            .font(.title3)

                        Text("Thank you for taking action — every report matters.")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 6)
                }

                Section("Most Reported Numbers") {
                    ForEach(topNumbers, id: \.number) { item in
                        NavigationLink {
                            NumberHistoryView(number: item.number)
                        } label: {
                            HStack {
                                Text(item.number)
                                    .font(.system(size: 20, weight: .semibold))
                                Spacer()
                                Text("\(item.count)")
                                    .font(.system(size: 20))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    if topNumbers.isEmpty {
                        Text("No reports yet. When you report a number, it will appear here.")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Recent Reports") {
                    ForEach(records.prefix(15), id: \.id) { r in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(r.calledFromNumber)
                                .font(.system(size: 20, weight: .semibold))
                            Text("Received: \(r.receivedAt.formatted(date: .abbreviated, time: .shortened))")
                                .font(.title3)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Impact")
        }
    }

    private var topNumbers: [(number: String, count: Int)] {
        let counts = Dictionary(grouping: records, by: { $0.calledFromNumber })
            .map { (key: $0.key, value: $0.value.count) }
            .sorted { $0.value > $1.value }
        return counts.map { ($0.key, $0.value) }
    }
}

private struct NumberHistoryView: View {
    let number: String
    @Query private var records: [ScamReportRecord]

    init(number: String) {
        self.number = number
        self._records = Query(filter: #Predicate<ScamReportRecord> { $0.calledFromNumber == number },
                              sort: \.createdAt,
                              order: .reverse)
    }

    var body: some View {
        List {
            Section {
                Text("Reports for \(number)")
                    .font(.title2).bold()
                Text("Count: \(records.count)")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            ForEach(records, id: \.id) { r in
                VStack(alignment: .leading, spacing: 6) {
                    Text(r.receivedAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.system(size: 18, weight: .semibold))
                    Text("\(r.contactMethodRaw) • \(r.wasRobocallOrRecorded ? "Robocall/Recorded" : "Live")")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                    if !r.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(r.notes)
                            .font(.title3)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("History")
    }
}
