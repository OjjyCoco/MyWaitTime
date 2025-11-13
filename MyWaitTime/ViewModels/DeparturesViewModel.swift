//
//  StopDetailViewModel.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 14/11/2025.
//

import Foundation
import Combine

class DeparturesViewModel: ObservableObject {

    @Published var departures: [RouteDeparture] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let cacheTTL: TimeInterval = 60
    private var lastLoadedAt: Date?
    private var cachedStopsKey: String?
    private var cachedDepartures: [RouteDeparture] = []

    private let service: DeparturesService = DeparturesService()

    func loadDepartures(for stops: [Stop]) async {
        let ids = Array(Set(stops.map { $0.id })).sorted()
        let key = ids.joined(separator: ",")
        print("cache key:", key)

        print("(DeparturesViewModel) lastLoadedAt:", String(describing: lastLoadedAt))
        if let last = lastLoadedAt,
           Date().timeIntervalSince(last) < cacheTTL,
           cachedStopsKey == key {
            print("Using cached departures. Age:", Date().timeIntervalSince(last))
            self.departures = cachedDepartures
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            let allDepartures = try await service.fetchDepartures(globalStopIds: ids)

            let departuresInRealTime = allDepartures.filter { rd in
                rd.itineraries.contains(where: { it in
                    it.scheduleItems.contains(where: { $0.isRealTime && !$0.isCancelled })
                })
            }

            self.departures = departuresInRealTime
            self.cachedDepartures = departuresInRealTime
            self.cachedStopsKey = key
            self.lastLoadedAt = Date()

        } catch let error as DeparturesServiceError {
            switch error {
            case .rateLimited:
                self.errorMessage = error.errorDescription
                self.departures = []
            default:
                if !cachedDepartures.isEmpty, cachedStopsKey == key {
                    self.departures = cachedDepartures
                } else {
                    self.errorMessage = error.errorDescription ?? String(localized: "errors.departures.loadFailed")
                    self.departures = []
                }
            }
            print("API error:", error)
        } catch {
            if !cachedDepartures.isEmpty,
               cachedStopsKey == key {
                self.departures = cachedDepartures
                print("Here I am  1 !")
            } else {
                self.errorMessage = String(localized: "errors.departures.loadFailed")
                print("Here I am 2 !")
                self.departures = []
            }
            print("API error:", error)
        }

        isLoading = false
    }
}
