//
//  SettingsView.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 14/11/2025.
//

import SwiftUI

@MainActor
struct SettingsView: View {
    // Persist the selected network id
    @AppStorage("selectedNetworkId") private var selectedNetworkId: String = ""

    // ViewModel fetching networks from API
    @StateObject private var networksViewModel = NetworksViewModel()

    // Helper to normalize strings (diacritics + case + trim)
    private func normalized(_ s: String) -> String {
        s.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .lowercased()
    }

    // Filtering based on search text across location and id
    private var filteredNetworks: [Network] {
        let query = normalized(networksViewModel.searchText)
        guard !query.isEmpty else {
            return networksViewModel.networks.sorted { ($0.location, $0.id) < ($1.location, $1.id) }
        }
        return networksViewModel.networks.filter { net in
            let loc = normalized(net.location)
            let nid = normalized(net.id)
            return loc.contains(query) || nid.contains(query)
        }
        .sorted { ($0.location, $0.id) < ($1.location, $1.id) }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("settings.network.sectionTitle") {
                    NavigationLink {
                        NetworkPickerView(
                            selectedNetworkId: $selectedNetworkId,
                            networks: filteredNetworks
                        )
                        .navigationTitle(Text("settings.network.choose"))
                        .searchable(text: $networksViewModel.searchText, prompt: Text("settings.network.searchPrompt"))
                    } label: {
                        HStack {
                            Text("settings.network.title")
                            Spacer()
                            // Show the selected id (or could map to location if desired)
                            Text(selectedNetworkId)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .truncationMode(.tail)
                        }
                    }
                }

                Section {
                    Text("settings.network.selected \(selectedNetworkId)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                // Discreet attribution
                Section {
                    EmptyView()
                } footer: {
                    HStack(spacing: 6) {
                        Image("TransitLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 24)
                            .accessibilityHidden(true)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 4)
                }
            }
            .navigationTitle(Text("tab.settings"))
        }
        .task {
            await networksViewModel.loadNetworks()
        }
    }
}

private struct NetworkPickerView: View {
    @Binding var selectedNetworkId: String
    let networks: [Network]

    // Deduplicate by network_id (Network.id), preserving the first occurrence order
    private var uniqueNetworks: [Network] {
        var seen = Set<String>()
        var result: [Network] = []
        result.reserveCapacity(networks.count)
        for net in networks {
            if !seen.contains(net.id) {
                seen.insert(net.id)
                result.append(net)
            }
        }
        return result
    }

    var body: some View {
        List {
            ForEach(uniqueNetworks, id: \.id) { network in
                Button {
                    selectedNetworkId = network.id
                } label: {
                    NetworkRow(
                        title: network.id,
                        subtitle: network.location.isEmpty ? network.id : network.location,
                        isSelected: network.id == selectedNetworkId
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct NetworkRow: View {
    let title: String
    let subtitle: String
    let isSelected: Bool

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if isSelected {
                Spacer()
                Image(systemName: "checkmark")
                    .foregroundStyle(.tint)
            }
        }
        .contentShape(Rectangle())
    }
}

#Preview {
    SettingsView()
}
