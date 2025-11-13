//
//  FavoritesViewModel.swift
//  MyWaitTime
//

import Foundation
import Combine

@MainActor
class FavoritesViewModel: ObservableObject {

    @Published var departures: [RouteDeparture] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    // Caching
    private var lastLoadedAt: Date?
    private let cacheTTL: TimeInterval = 60 // seconds
    private var cachedFavoritesKey: String?
    private var cachedDepartures: [RouteDeparture] = []

    private let service = DeparturesService()

    func loadDepartures(favorites: [Favorite]) async {
        let key = favorites
            .sorted { $0.id < $1.id }
            .map { "\($0.globalStopId)|\($0.globalRouteId)" }
            .joined(separator: ",")

        // Reuse cache if valid
        print("cache key:", key)
        print("(FavoritesViewModel) lastLoadedAt:", String(describing: lastLoadedAt))
        if let last = lastLoadedAt,
           Date().timeIntervalSince(last) < cacheTTL,
           cachedFavoritesKey == key {
            print("Using cached departures. Age:", Date().timeIntervalSince(last))
            self.departures = cachedDepartures
            return
        }

        isLoading = true
        errorMessage = nil
        departures = []

        do {
            // Collect unique global_stop_ids
            let allStopIds = Array(Set(favorites.map { $0.globalStopId })).sorted()

            // If no favorites, nothing to do
            if allStopIds.isEmpty {
                self.departures = []
                self.cachedDepartures = []
                self.cachedFavoritesKey = key
                self.lastLoadedAt = Date()
                isLoading = false
                return
            }

            // Single request for all stops
            let allDepartures = try await service.fetchDepartures(globalStopIds: allStopIds)

            // Build a set of favorites for quick filtering
            let favoritePairs: Set<Favorite> = Set(favorites)

            // Keep only favorite routes
            let favoritesDepartures = allDepartures.filter { rd in
                guard let stopId = rd.globalStopId else { return false }
                let candidate = Favorite(globalStopId: stopId, globalRouteId: rd.globalRouteId)
                return favoritePairs.contains(candidate)
            }

            // Update state and cache
            self.departures = favoritesDepartures
            self.cachedDepartures = favoritesDepartures
            self.cachedFavoritesKey = key
            self.lastLoadedAt = Date()

        } catch {
            // On error, if we have cache for this key, keep it
            if !cachedDepartures.isEmpty,
               cachedFavoritesKey == key {
                self.departures = cachedDepartures
            } else {
                errorMessage = String(localized: "errors.favorites.loadFailed")
            }
        }

        isLoading = false
    }
}
