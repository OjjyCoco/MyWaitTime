//
//  NetworksService.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 27/11/2025.
//

import Foundation

class NetworksService {
    private let baseURL = URL(string: "https://external.transitapp.com/v3/public/")!
    private let apiKey: String = Secrets.transitAPIKey
    
    func fetchNetworks() async throws -> [Network] {
        let url = baseURL.appendingPathComponent("available_networks")

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue(apiKey, forHTTPHeaderField: "apiKey")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoded = try JSONDecoder().decode(NetworksResponse.self, from: data)
        return decoded.networks
    }
}
