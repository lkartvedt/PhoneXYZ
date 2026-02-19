//
//  LookupView.swift
//  PhoneXYZ
//
//  Created by Lindsey Kartvedt on 2/16/26.
//

import SwiftUI
import UIKit

struct LookupView: View {
    let client: NumverifyClient
    
    // Country picker + local number input
    @State private var selectedCountry: Country = CountryData.countries.first(where: { $0.regionCode == "US" }) ?? CountryData.countries[0]
    @State private var localNumber: String = ""
    @State private var lastLookupE164: String?
    
    @State private var friendlyLocation: String?
    private let resolver = LocationResolver()

    @State private var isLoading = false
    @State private var result: NumverifyResult?
    @State private var errorText: String?
    
    @State private var showCountryPicker = false
    @State private var showReportSheet = false
    
    @FocusState private var numberFocused: Bool
    
    private func digitsOnly(_ s: String) -> String {
        s.filter { $0.isNumber }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    
                    Text("enter_phone")
                        .font(.title2).bold()
                    
                    HStack(spacing: 12) {
                        Button {
                            showCountryPicker = true
                        } label: {
                            HStack(spacing: 8) {
                                Text(selectedCountry.dialCode)
                                    .font(.system(size: 22, weight: .bold))
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .padding(.vertical, 12)
                            .padding(.horizontal, 12)
                            .background(.thinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        
                        TextField("Phone number", text: $localNumber)
                            .keyboardType(.phonePad)
                            .font(.system(size: 22))
                            .padding(14)
                            .background(.thinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .focused($numberFocused)
                        
                    }
                    
                    Button {
                        Task { await lookup() }
                    } label: {
                        HStack {
                            Spacer()
                            Text(isLoading ? "Looking up…" : "look_up_button")
                                .font(.system(size: 24, weight: .bold))
                            Spacer()
                        }
                        .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isLoading)
                    
                    if let errorText {
                        Text(errorText)
                            .font(.title3)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.leading)
                    }
                    
                    
                    if let r = result {
                        ResultCard(result: r, friendlyLocation: friendlyLocation)

                        Button {
                            showReportSheet = true
                        } label: {
                            Text("report_this_number")
                                .font(.system(size: 22, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                        .buttonStyle(.borderedProminent)
                        .padding(.top, 8)
                    }
                    
                    Spacer(minLength: 30)
                }
                .padding(20)
            }
            .hideKeyboardOnTapOrDrag()
            .navigationTitle("look_up_title")
            .sheet(isPresented: $showCountryPicker) {
                CountryPickerView(
                    selected: $selectedCountry
                )
            }
            .sheet(isPresented: $showReportSheet) {
                ReportWebFlowView(calledFromNumber: fullE164Number, context: .modalFromLookup)
            }
        }
    }
    
    private var fullE164Number: String {
        let digits = digitsOnly(localNumber)
        return selectedCountry.dialCode + digits
    }
    
    @MainActor
    private func lookup() async {
        // Dismiss keyboard when pressing Look Up
        numberFocused = false

        errorText = nil
        result = nil
        isLoading = true
        defer { isLoading = false }

        let digits = digitsOnly(localNumber)
        localNumber = digits

        if digits.isEmpty {
            errorText = "enter_phone_number_str"
            lastLookupE164 = nil
            return
        }

        let e164 = selectedCountry.dialCode + digits
        lastLookupE164 = e164

        do {
            let r = try await client.lookup(numberRaw: e164)

            // Treat valid=false as "no results"
            if r.valid != true {
                result = nil
                errorText = "Please double check the phone number was entered correctly.\n\nNumber used: \(e164)"
                return
            }

            result = r
            
            friendlyLocation = await resolver.friendlyPlace(
                locationRaw: r.location,
                countryName: r.country_name,
                countryCode: r.country_code
            )

        } catch {
            errorText = "Please double check the phone number was entered correctly.\n\nNumber used: \(e164)"
        }
    }

}

extension View {
    func hideKeyboardOnTapOrDrag() -> some View {
        self
            .onTapGesture { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
            .simultaneousGesture(
                DragGesture(minimumDistance: 10)
                    .onChanged { _ in
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
            )
    }
}

private struct ResultCard: View {
    let result: NumverifyResult
    let friendlyLocation: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(result.valid == true ? "Valid Number" : "Not Valid / Unknown")
                .font(.title2).bold()

            row("Number", result.international_format ?? result.number)
            row("Location", friendlyLocation ?? result.location)
            row("Carrier", result.carrier)
            row("Line Type", result.line_type)

            Text("location_disclosure")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 6)
        }
        .padding(16)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private func row(_ label: String, _ value: String?) -> some View {
        HStack(alignment: .top) {
            Text(label + ":")
                .font(.system(size: 20, weight: .semibold))
                .frame(width: 110, alignment: .leading)
            Text(value?.isEmpty == false ? value! : "—")
                .font(.system(size: 20))
        }
    }
}

private struct CountryPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selected: Country

    @State private var searchText: String = ""

    var filtered: [Country] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return CountryData.countries }
        return CountryData.countries.filter {
            $0.name.localizedCaseInsensitiveContains(q) ||
            $0.dialCode.contains(q) ||
            $0.regionCode.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        NavigationStack {
            List(filtered) { c in
                Button {
                    selected = c
                    dismiss()
                } label: {
                    HStack {
                        Text(c.name)
                        Spacer()
                        Text(c.dialCode)
                            .foregroundStyle(.secondary)
                    }
                    .font(.system(size: 20))
                }
            }
            .navigationTitle("country_code")
            .searchable(text: $searchText, prompt: "search_country_code")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("done_button") { dismiss() }
                }
            }
        }
    }
}
