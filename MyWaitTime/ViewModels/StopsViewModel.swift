//
//  SearchViewModel.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 14/11/2025.
//

import Foundation
import Combine
import SwiftUI

@MainActor
class StopsViewModel: ObservableObject {
    @Published var stops: [Stop] = []
    @Published var searchText: String = ""

    @AppStorage("selectedNetworkId") private var selectedNetworkId: String = ""
    // Make service mutable so we can rebuild it when the network changes
    private var service: StopsService?

    // Track which network this VM is currently configured for
    private var currentNetworkId: String?

    // Caching
    private var lastLoadedAt: Date?
    private let cacheTTL: TimeInterval = 300 // seconds
    private var cachedStopsKey: String?
    private var cachedStops: [Stop] = []

    private var filteredStops: [Stop] {
        let normalizedQuery = searchText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .lowercased()
        guard !normalizedQuery.isEmpty else { return stops }
        return stops.filter { stop in
            let normalizedName = stop.stopName
                .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
                .lowercased()
            return normalizedName.contains(normalizedQuery)
        }
    }

    var uniqueFilteredStops: [Stop] {
        var seen = Set<String>()
        var result: [Stop] = []
        for stop in filteredStops {
            let key = "\(stop.cityName)_\(stop.stopName)"
            if !seen.contains(key) {
                seen.insert(key)
                result.append(stop)
            }
        }
        return result
    }

    // Ensure the VM is configured for the given network id.
    // Only rebuild service and clear state if the id actually changed.
    func ensureNetwork(id: String) {
        // If empty, clear everything
        guard !id.isEmpty else {
            currentNetworkId = nil
            service = nil
            stops = []
            cachedStops = []
            cachedStopsKey = nil
            lastLoadedAt = nil
            return
        }

        // If already configured for this id, do nothing (keep cache)
        if currentNetworkId == id {
            return
        }

        // Network changed: rebuild service and clear state so we don't mix data
        currentNetworkId = id
        service = StopsService(networkId: id)
        stops = []
        cachedStops = []
        cachedStopsKey = nil
        lastLoadedAt = nil
    }

    func loadStops() async {
        guard !selectedNetworkId.isEmpty else {
            stops = []
            cachedStops = []
            cachedStopsKey = nil
            lastLoadedAt = nil
            return
        }

        // Ensure service exists for current network
        if service == nil {
            service = StopsService(networkId: selectedNetworkId)
            currentNetworkId = selectedNetworkId
        }

        let key = "network:\(selectedNetworkId)"
        print("key: ", key)
        print("cachedStopsKey", cachedStopsKey as Any)
        if let last = lastLoadedAt,
           Date().timeIntervalSince(last) < cacheTTL,
           cachedStopsKey == key {
            self.stops = cachedStops
            return
        }

        guard let service else {
            self.stops = []
            return
        }

        do {
            let allStops = try await service.fetchStops()
            self.stops = allStops
            self.cachedStops = allStops
            self.cachedStopsKey = key
            self.lastLoadedAt = Date()
            print("[API] Stops récupérés : \(allStops.count) arrêts")
        } catch {
            if !cachedStops.isEmpty, cachedStopsKey == key {
                self.stops = cachedStops
            } else {
                print("Erreur récupération arrêts:", error)
                self.stops = []
            }
        }
    }
}

