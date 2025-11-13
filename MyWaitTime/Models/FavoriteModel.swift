//
//  FavoriteModel.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 15/11/2025.
//

import Foundation

struct Favorite: Identifiable, Codable, Hashable {
    var id: String { "\(globalStopId)_\(globalRouteId)" }
    let globalStopId: String
    let globalRouteId: String
}
