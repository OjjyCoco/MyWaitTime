//
//  StopsService.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 14/11/2025.
//

import Foundation

class StopsService {
    private let baseURL = URL(string: "https://external.transitapp.com/v3/public/")!
    private let apiKey: String = Secrets.transitAPIKey
    private let networkId: String

    init(networkId: String) {
        self.networkId = networkId
    }

    func fetchStops() async throws -> [Stop] {
        var url = baseURL.appendingPathComponent("stops_for_network")
        url = URL(string: "\(url.absoluteString)?network_id=\(networkId)")!

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue(apiKey, forHTTPHeaderField: "apiKey")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoded = try JSONDecoder().decode(StopsResponse.self, from: data)
        return decoded.stops
    }
}
