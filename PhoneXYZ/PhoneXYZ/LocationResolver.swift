//
//  LocationResolver.swift
//  PhoneXYZ
//
//  Created by Lindsey Kartvedt on 2/16/26.
//


import Foundation
import CoreLocation

actor LocationResolver {
    private let geocoder = CLGeocoder()
    private var cache: [String: String] = [:]

    /// Turns Numverify's location + country into a human-friendly place string.
    func friendlyPlace(locationRaw: String?, countryName: String?, countryCode: String?) async -> String? {
        let loc = (locationRaw ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !loc.isEmpty else { return nil }

        // Cache key
        let key = "\(loc)|\(countryName ?? "")|\(countryCode ?? "")"
        if let cached = cache[key] { return cached }

        // Build a query for geocoding (more context helps)
        var parts: [String] = [loc]
        if let cn = countryName, !cn.isEmpty { parts.append(cn) }
        else if let cc = countryCode, !cc.isEmpty { parts.append(cc) }

        let query = parts.joined(separator: ", ")

        do {
            let placemarks = try await geocoder.geocodeAddressString(query)
            if let pm = placemarks.first {
                // Prefer city/town/locality, fall back to name.
                let city = pm.locality ?? pm.subLocality ?? pm.name
                let region = pm.administrativeArea // e.g., CA
                let country = pm.country

                let pretty = [city, region].compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }
                    .joined(separator: ", ")

                let final = pretty.isEmpty ? (country ?? loc) : (country != nil ? "\(pretty), \(country!)" : pretty)

                cache[key] = final
                return final
            }
        } catch {
            // ignore
        }

        // Fallback: just show raw location + country if available
        if let cn = countryName, !cn.isEmpty {
            let fallback = "\(loc), \(cn)"
            cache[key] = fallback
            return fallback
        }

        cache[key] = loc
        return loc
    }
}
