//
//  StopModel.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 14/11/2025.
//

import Foundation

struct Stop: Identifiable, Codable, Hashable {
    let id: String
    let cityName: String
    let routeType: Int
    let stopName: String
    let wheelchairBoarding: Int

    enum CodingKeys: String, CodingKey {
        case id = "global_stop_id"
        case cityName = "city_name"
        case routeType = "route_type"
        case stopName = "stop_name"
        case wheelchairBoarding = "wheelchair_boarding"
    }
}

struct StopsResponse: Codable {
    let stops: [Stop]
}


