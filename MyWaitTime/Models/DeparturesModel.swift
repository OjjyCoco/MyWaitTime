//
//  StopDeparturesModel.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 14/11/2025.
//

import Foundation

struct DeparturesResponse: Decodable {
    let routeDepartures: [RouteDeparture]

    enum CodingKeys: String, CodingKey {
        case routeDepartures = "route_departures"
    }
}

struct RouteDeparture: Decodable, Identifiable {
    var id: String { globalRouteId + (globalStopId ?? "") }

    let globalRouteId: String
    let globalStopId: String?
    let routeShortName: String
    let routeLongName: String
    let routeColor: String
    let routeTextColor: String
    let modeName: String
    let itineraries: [Itinerary]

    enum CodingKeys: String, CodingKey {
        case globalRouteId = "global_route_id"
        case globalStopId = "global_stop_id"
        case routeShortName = "route_short_name"
        case routeLongName = "route_long_name"
        case routeColor = "route_color"
        case routeTextColor = "route_text_color"
        case modeName = "mode_name"
        case itineraries
    }
}

struct Itinerary: Decodable {
    let mergedHeadsign: String
    let scheduleItems: [ScheduleItem]

    enum CodingKeys: String, CodingKey {
        case mergedHeadsign = "merged_headsign"
        case scheduleItems = "schedule_items"
    }
}

struct ScheduleItem: Decodable {
    let arrivalTime: Int
    let isRealTime: Bool
    let isCancelled: Bool

    enum CodingKeys: String, CodingKey {
        case arrivalTime = "arrival_time"
        case isRealTime = "is_real_time"
        case isCancelled = "is_cancelled"
    }
}

