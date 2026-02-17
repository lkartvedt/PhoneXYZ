//
//  NumverifyClient.swift
//  PhoneXYZ
//
//  Created by Lindsey Kartvedt on 2/16/26.
//


import Foundation

actor NumverifyClient {
    let proxyBaseURL: URL

    init(proxyBaseURL: URL) {
        self.proxyBaseURL = proxyBaseURL
    }

    func lookup(numberRaw: String) async throws -> NumverifyResult {
        let sanitized = sanitize(numberRaw)
        guard !sanitized.isEmpty else { throw URLError(.badURL) }

        var comps = URLComponents(url: proxyBaseURL, resolvingAgainstBaseURL: false)
        var items = comps?.queryItems ?? []
        items.append(URLQueryItem(name: "number", value: sanitized))
        comps?.queryItems = items

        guard let url = comps?.url else { throw URLError(.badURL) }

        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        req.timeoutInterval = 20

        let (data, resp) = try await URLSession.shared.data(for: req)
        if let http = resp as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(NumverifyResult.self, from: data)
    }

    private func sanitize(_ s: String) -> String {
        // keep + and digits
        let allowed = CharacterSet(charactersIn: "+0123456789")
        return String(s.unicodeScalars.filter { allowed.contains($0) })
    }
}
