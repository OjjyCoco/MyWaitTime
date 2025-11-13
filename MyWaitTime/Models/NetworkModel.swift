//
//  NetworkModel.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 27/11/2025.
//

import Foundation

struct Network: Identifiable, Codable, Hashable {
    let id: String
    let countryCode: String
    let inBeta: Bool
    let location: String

    enum CodingKeys: String, CodingKey {
        case id = "network_id"
        case countryCode = "country_code"
        case inBeta = "network_in_beta"
        case location = "network_location"
    }
}

struct NetworksResponse: Codable {
    let networks: [Network]
}
