//
//  SecretsDecoder.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 05/12/2025.
//

import Foundation

enum Secrets {
    static var transitAPIKey: String {
        guard let key = Bundle.main.infoDictionary?["TRANSIT_API_KEY"] as? String else {
            fatalError("Missing TRANSIT_API_KEY in Secrets")
        }
        return key
    }
}
