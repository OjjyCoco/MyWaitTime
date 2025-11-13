//
//  SearchView.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 14/11/2025.
//

import SwiftUI

struct StopsView: View {
    @StateObject private var viewModel = StopsViewModel()
    @AppStorage("selectedNetworkId") private var selectedNetworkId: String = ""

    var body: some View {
        NavigationStack {
            Group {
                if selectedNetworkId.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "gearshape")
                            .font(.system(size: 32))
                            .foregroundStyle(.secondary)
                        Text("stops.selectNetworkHint")
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    List(viewModel.uniqueFilteredStops) { stop in
                        NavigationLink {
                            let group = groupStopsFor(stop: stop, allStops: viewModel.stops)
                            DeparturesView(stop: stop, allStops: group)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(stop.stopName)
                                    .font(.headline)
                                Text(stop.cityName)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .searchable(text: $viewModel.searchText,
                                prompt: Text("stops.searchPrompt"))
                    // Reload when the selected network changes
                    .task(id: selectedNetworkId) {
                        // Configure VM only if the network actually changed
                        viewModel.ensureNetwork(id: selectedNetworkId)
                        await viewModel.loadStops()
                    }
                }
            }
            .navigationTitle(Text("tab.search"))
        }
    }
    
    func groupStopsFor(stop: Stop, allStops: [Stop]) -> [Stop] {
        allStops.filter { $0.stopName == stop.stopName }
    }
}

#Preview {
    StopsView()
}
