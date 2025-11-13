//
//  StopDeparturesService.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 14/11/2025.
//

import Foundation

enum DeparturesServiceError: Error, LocalizedError {
    case badServerResponse
    case rateLimited
    case decodingError
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .badServerResponse:
            return "The server returned an invalid response."
        case .rateLimited:
            return "Too many requests. Please wait a few moments and try again."
        case .decodingError:
            return "Failed to decode the server response."
        case .unknown(let error):
            return "An unknown error occurred: \(error.localizedDescription)"
        }
    }
}

class DeparturesService {
    private let baseURL = URL(string: "https://external.transitapp.com/v3/public/")!
    private let apiKey = Secrets.transitAPIKey

    func fetchDepartures(globalStopIds: [String]) async throws -> [RouteDeparture] {
        let ids = globalStopIds.joined(separator: ",")

        var url = baseURL.appendingPathComponent("stop_departures")
        url = URL(string: "\(url.absoluteString)?global_stop_ids=\(ids)")!

        print("URL:", url.absoluteString)

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue(apiKey, forHTTPHeaderField: "apiKey")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            guard let http = response as? HTTPURLResponse else {
                throw DeparturesServiceError.badServerResponse
            }

            if http.statusCode == 429 {
                print("HTTP: 429")
                print("BODY:", String(data: data, encoding: .utf8) ?? "No body")
                throw DeparturesServiceError.rateLimited
            }

            if !(200...299).contains(http.statusCode) {
                print("HTTP:", http.statusCode)
                print("BODY:", String(data: data, encoding: .utf8) ?? "No body")
                throw DeparturesServiceError.badServerResponse
            }

            let decoded = try JSONDecoder().decode(DeparturesResponse.self, from: data)
            return decoded.routeDepartures
            
        } catch let error as DeparturesServiceError {
            throw error
        } catch let decodingError as DecodingError {
            print("Decoding error:", decodingError)
            throw DeparturesServiceError.decodingError
        } catch {
            throw DeparturesServiceError.unknown(error)
        }
    }
}
