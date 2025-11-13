//
//  FavoritesView.swift
//  MyWaitTime
//

import SwiftUI

struct FavoritesView: View {

    @ObservedObject private var favorites = FavoritesManager.shared
    @StateObject private var viewModel = FavoritesViewModel()
    // TO DO : Try not to use another VM
    @StateObject private var stopsViewModel = StopsViewModel()
    
    var body: some View {
        // Dictionary for fast lookup: global_stop_id -> Stop
        let stopsById: [String: Stop] = Dictionary(uniqueKeysWithValues: stopsViewModel.stops.map { ($0.id, $0) })
        
        NavigationStack {
            List {
                if viewModel.isLoading {
                    ProgressView("loading.generic")
                }

                // ONE SECTION PER ROUTE
                ForEach(viewModel.departures) { departure in
                    let globalStopId = departure.globalStopId ?? "UNKNOWN"
                    let stopName = stopsById[globalStopId]?.stopName ?? String(localized: "common.unknown")

                    Section(header: HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(departure.routeShortName) • \(departure.modeName)")
                                .font(.headline)
                            Text(stopName)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        FavoriteButton(globalStopId: globalStopId, globalRouteId: departure.globalRouteId)
                    }) {
                        DepartureRowView(departure: departure)
                    }
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        let stopId = viewModel.departures[index].globalStopId ?? "UNKNOWN"
                        let routeId = viewModel.departures[index].globalRouteId
                        let fav = Favorite(globalStopId: stopId, globalRouteId: routeId)
                        favorites.toggleFavorite(fav)
                    }

                    Task {
                        await viewModel.loadDepartures(favorites: favorites.favorites)
                    }
                }
            }
            .navigationTitle(Text("tab.favorites"))
            .task {
                // Load favorite departures
                await viewModel.loadDepartures(favorites: favorites.favorites)
            }
            .task {
                // Load stops to map stopId -> stopName
                await stopsViewModel.loadStops()
                
                print("stopsById count:", stopsById.count)
                for (id, stop) in stopsById.sorted(by: { $0.key < $1.key }) {
                    print("- key: \(id) | stopName: \(stop.stopName) | city: \(stop.cityName) | routeType: \(stop.routeType) | wheelchair: \(stop.wheelchairBoarding)")
                }
            }
        }
    }
}
