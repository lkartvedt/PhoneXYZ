//
//  Country.swift
//  PhoneXYZ
//
//  Created by Lindsey Kartvedt on 2/16/26.
//


import Foundation

struct Country: Identifiable, Equatable {
    let id = UUID()
    let regionCode: String   // e.g., "US"
    let name: String         // e.g., "United States"
    let dialCode: String     // e.g., "+1"
}

enum CountryData {
    /// A practical, scrollable list. (You can expand later; this covers the vast majority of spam sources.)
    /// If you want a full world list, tell me and I’ll drop in the complete dataset.
    static let countries: [Country] = [
        Country(regionCode: "US", name: "United States", dialCode: "+1"),
        Country(regionCode: "CA", name: "Canada", dialCode: "+1"),
        Country(regionCode: "MX", name: "Mexico", dialCode: "+52"),

        Country(regionCode: "GB", name: "United Kingdom", dialCode: "+44"),
        Country(regionCode: "IE", name: "Ireland", dialCode: "+353"),
        Country(regionCode: "FR", name: "France", dialCode: "+33"),
        Country(regionCode: "DE", name: "Germany", dialCode: "+49"),
        Country(regionCode: "ES", name: "Spain", dialCode: "+34"),
        Country(regionCode: "IT", name: "Italy", dialCode: "+39"),
        Country(regionCode: "NL", name: "Netherlands", dialCode: "+31"),
        Country(regionCode: "BE", name: "Belgium", dialCode: "+32"),
        Country(regionCode: "CH", name: "Switzerland", dialCode: "+41"),
        Country(regionCode: "AT", name: "Austria", dialCode: "+43"),
        Country(regionCode: "SE", name: "Sweden", dialCode: "+46"),
        Country(regionCode: "NO", name: "Norway", dialCode: "+47"),
        Country(regionCode: "DK", name: "Denmark", dialCode: "+45"),
        Country(regionCode: "FI", name: "Finland", dialCode: "+358"),
        Country(regionCode: "PL", name: "Poland", dialCode: "+48"),
        Country(regionCode: "PT", name: "Portugal", dialCode: "+351"),
        Country(regionCode: "GR", name: "Greece", dialCode: "+30"),

        Country(regionCode: "AU", name: "Australia", dialCode: "+61"),
        Country(regionCode: "NZ", name: "New Zealand", dialCode: "+64"),

        Country(regionCode: "IN", name: "India", dialCode: "+91"),
        Country(regionCode: "PK", name: "Pakistan", dialCode: "+92"),
        Country(regionCode: "BD", name: "Bangladesh", dialCode: "+880"),
        Country(regionCode: "LK", name: "Sri Lanka", dialCode: "+94"),

        Country(regionCode: "CN", name: "China", dialCode: "+86"),
        Country(regionCode: "HK", name: "Hong Kong", dialCode: "+852"),
        Country(regionCode: "TW", name: "Taiwan", dialCode: "+886"),
        Country(regionCode: "JP", name: "Japan", dialCode: "+81"),
        Country(regionCode: "KR", name: "South Korea", dialCode: "+82"),
        Country(regionCode: "SG", name: "Singapore", dialCode: "+65"),
        Country(regionCode: "PH", name: "Philippines", dialCode: "+63"),
        Country(regionCode: "TH", name: "Thailand", dialCode: "+66"),
        Country(regionCode: "VN", name: "Vietnam", dialCode: "+84"),
        Country(regionCode: "MY", name: "Malaysia", dialCode: "+60"),
        Country(regionCode: "ID", name: "Indonesia", dialCode: "+62"),

        Country(regionCode: "BR", name: "Brazil", dialCode: "+55"),
        Country(regionCode: "AR", name: "Argentina", dialCode: "+54"),
        Country(regionCode: "CL", name: "Chile", dialCode: "+56"),
        Country(regionCode: "CO", name: "Colombia", dialCode: "+57"),
        Country(regionCode: "PE", name: "Peru", dialCode: "+51"),

        Country(regionCode: "ZA", name: "South Africa", dialCode: "+27"),
        Country(regionCode: "NG", name: "Nigeria", dialCode: "+234"),
        Country(regionCode: "KE", name: "Kenya", dialCode: "+254"),
        Country(regionCode: "GH", name: "Ghana", dialCode: "+233"),
        Country(regionCode: "EG", name: "Egypt", dialCode: "+20"),
        Country(regionCode: "MA", name: "Morocco", dialCode: "+212"),

        Country(regionCode: "IL", name: "Israel", dialCode: "+972"),
        Country(regionCode: "TR", name: "Turkey", dialCode: "+90"),
        Country(regionCode: "SA", name: "Saudi Arabia", dialCode: "+966"),
        Country(regionCode: "AE", name: "United Arab Emirates", dialCode: "+971"),
        Country(regionCode: "QA", name: "Qatar", dialCode: "+974"),
        Country(regionCode: "KW", name: "Kuwait", dialCode: "+965")
    ]
}
