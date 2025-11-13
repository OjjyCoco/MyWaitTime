//
//  ContentView.swift
//  MyWaitTimeWatch Watch App
//
//  Created by Nathan Heckmann on 17/11/2025.
//

import SwiftUI

struct ContentViewWatch: View {
    @ObservedObject private var favorites = FavoritesManager.shared
    @StateObject private var favoritesViewModel = FavoritesViewModel()
    @StateObject private var stopsViewModel = StopsViewModel()
    let current = WCManagerWatchOS.shared

    // Avoid reloading departures before stops are loaded
    @State private var didLoadStops = false

    var body: some View {
        let stopsById: [String: Stop] = Dictionary(uniqueKeysWithValues: stopsViewModel.stops.map { ($0.id, $0) })

        NavigationStack {
            List {
                if favoritesViewModel.isLoading {
                    ProgressView("loading.generic")
                }

                ForEach(favoritesViewModel.departures) { departure in
                    let globalStopId = departure.globalStopId ?? "UNKNOWN"
                    let stopName = stopsById[globalStopId]?.stopName ?? String(localized: "common.unknown")

                    Section(header:
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(departure.routeShortName) • \(departure.modeName)")
                                    .font(.headline)
                                    .lineLimit(1)
                                Text(stopName)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 6)
                        }
                    ) {
                        DepartureRowView(departure: departure)
                    }
                }

                if !favoritesViewModel.isLoading && favoritesViewModel.departures.isEmpty {
                    if favorites.favorites.isEmpty {
                        Text("watch.addFavoritesHint")
                            .foregroundStyle(.secondary)
                    } else if didLoadStops {
                        Text("watch.noDeparturesForFavorites")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle(Text("tab.favorites"))
            // Pull-to-refresh on watchOS (watchOS 10+)
            .refreshable {
                await loadDeparturesIfPossible()
            }
            .task {
                // 1) Load stops once
                if !didLoadStops {
                    await stopsViewModel.loadStops()
                    didLoadStops = true
                    
                    print("stopsById count:", stopsById.count)
                    for (id, stop) in stopsById.sorted(by: { $0.key < $1.key }) {
                        print("- key: \(id) | stopName: \(stop.stopName) | city: \(stop.cityName) | routeType: \(stop.routeType) | wheelchair: \(stop.wheelchairBoarding)")
                    }

                    // 2) First departures load with current state
                    await loadDeparturesIfPossible()
                }
            }
            // 3) React to favorites updates (including those received via WatchConnectivity)
            .onChange(of: favorites.favorites) { oldValue, newValue in
                Task {
                    await loadDeparturesIfPossible()
                }
            }
            // Optional explicit refresh button in toolbar
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await loadDeparturesIfPossible() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(favoritesViewModel.isLoading || !didLoadStops)
                }
            }
        }
    }

    // Helper to avoid launching without stops
    private func loadDeparturesIfPossible() async {
        guard didLoadStops else {
            print("[WatchUI] loadDeparturesIfPossible: skipped (stops not loaded yet)")
            return
        }
        let favs = favorites.favorites
        let ids = favs.map { "\($0.globalStopId)|\($0.globalRouteId)" }
        print("[WatchUI] loading departures for favorites (count=\(favs.count)):", ids)
        await favoritesViewModel.loadDepartures(favorites: favs)
        print("[WatchUI] departures loaded =", favoritesViewModel.departures.count)
    }
}


#Preview {
    ContentViewWatch()
}
