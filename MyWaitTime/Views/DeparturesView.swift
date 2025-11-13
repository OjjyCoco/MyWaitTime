//
//  StopDetailView.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 14/11/2025.
//

import SwiftUI

// MARK: - MAIN DEPARTURES VIEW

struct DeparturesView: View {
    let stop: Stop
    let allStops: [Stop]

    // Use the shared instance from the environment instead of creating a new one, so the DepartureView is not killed and the cache is working
    @EnvironmentObject private var viewModel: DeparturesViewModel
    @State private var showingErrorAlert = false

    var body: some View {
        List {
            if viewModel.isLoading {
                ProgressView("Loading…")
            }

            ForEach(viewModel.departures) { departure in
                let globalStopId = departure.globalStopId ?? "UNKNOWN"
                Section(header: HStack {
                    Text("\(departure.routeShortName) • \(departure.modeName)")
                        .font(.headline)
                    Spacer()
                    FavoriteButton(globalStopId: globalStopId, globalRouteId: departure.globalRouteId)
                }) {
                    DepartureRowView(departure: departure)
                }
            }
        }
        .navigationTitle(stop.stopName)
        .task {
            await viewModel.loadDepartures(for: allStops)
        }
        .onChange(of: viewModel.errorMessage) { newValue in
            showingErrorAlert = newValue != nil
        }
        .alert(isPresented: $showingErrorAlert) {
            Alert(
                title: Text("Error"),
                message: Text(viewModel.errorMessage ?? ""),
                dismissButton: .default(Text("OK")) {
                    viewModel.errorMessage = nil
                }
            )
        }
    }
}


// MARK: - SUBVIEW: FAVORITE BUTTON (OPTION C)

struct FavoriteButton: View {
    let globalStopId: String
    let globalRouteId: String
    
    @ObservedObject private var favorites = FavoritesManager.shared

    var body: some View {
        let fav = Favorite(globalStopId: globalStopId, globalRouteId: globalRouteId)

        Button {
            favorites.toggleFavorite(fav)
        } label: {
            Image(systemName: favorites.isFavorite(fav) ? "star.fill" : "star")
                .foregroundStyle(.yellow)
        }
        .buttonStyle(.plain)
    }
}



// MARK: - SUBVIEW: ROW FOR ONE ROUTE

struct DepartureRowView: View {
    let departure: RouteDeparture

    var body: some View {
        ForEach(departure.itineraries, id: \.mergedHeadsign) { itinerary in
            ItineraryView(departure: departure, itinerary: itinerary)
        }
    }
}


// MARK: - SUBVIEW: ITINERARY (HEADSIGN + PASSAGES)

struct ItineraryView: View {
    let departure: RouteDeparture
    let itinerary: Itinerary

    var body: some View {
        HStack(alignment: .top, spacing: 12) {

            // Badge ligne (A, C, D…)
            Text(departure.routeShortName)
                .padding(8)
                .background(Color(hex: departure.routeColor))
                .foregroundColor(Color(hex: departure.routeTextColor))
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .font(.headline)

            VStack(alignment: .leading, spacing: 4) {

                // Direction
                Text(itinerary.mergedHeadsign)
                    .font(.body)

                let now = Int(Date().timeIntervalSince1970)
                let realUpcomingItems = itinerary.scheduleItems
                    .filter { $0.isRealTime && !$0.isCancelled && $0.arrivalTime > now }
                    .sorted { $0.arrivalTime < $1.arrivalTime }

                if realUpcomingItems.isEmpty {
                    Text("Aucun temps réel")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(realUpcomingItems, id: \.arrivalTime) { item in
                        HStack(spacing: 6) {
                            Image(systemName: "wifi")
                                .font(.caption)
                                .foregroundStyle(.blue)

                            Text(fixedTimeString(unixSeconds: item.arrivalTime, now: now))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private func fixedTimeString(unixSeconds: Int, now: Int) -> String {
        let remaining = max(0, unixSeconds - now)

        if remaining < 60 {
            // "<n> s"
            let seconds = remaining
            return String(localized: "time.seconds.short", defaultValue: "\(seconds) s", table: "Localizable")
                .replacingOccurrences(of: "%d", with: "\(seconds)")
        }

        let totalMinutes = remaining / 60
        let seconds = remaining % 60

        if totalMinutes < 60 {
            // "Mmn SSs" -> e.g., "5m 07s"
            let mm = totalMinutes
            let ss = String(format: "%02d", seconds)
            let template = String(localized: "time.minutesSeconds.short", defaultValue: "%dm %02ds", table: "Localizable")
            return template
                .replacingOccurrences(of: "%d", with: "\(mm)")
                .replacingOccurrences(of: "%02d", with: ss)
        }

        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        let mm = String(format: "%02d", minutes)
        let ss = String(format: "%02d", seconds)
        // "H:MM:SS"
        return "\(hours):\(mm):\(ss)"
    }
}

extension Color {
    init(hex: String) {
        let int = Int(hex, radix: 16) ?? 0
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double((int >> 0) & 0xFF) / 255.0
        self = Color(red: r, green: g, blue: b)
    }
}
