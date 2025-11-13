//
//  ContentView.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 13/11/2025.
//

import SwiftUI

struct ContentView: View {
    // Create one shared instance for the whole app session, otherwise the cache won't work, as the view is destroyed each time (DeparturesView is created from StopsView)
    @StateObject private var departuresViewModel = DeparturesViewModel()

    // Control the selected tab. Default to "favorites"
    @State private var selection: Tab = .favorites

    enum Tab: Hashable {
        case search
        case favorites
        case settings
    }

    var body: some View {
        TabView(selection: $selection) {
            StopsView()
                .tabItem {
                    Label("tab.search", systemImage: "magnifyingglass")
                }
                .tag(Tab.search)

            FavoritesView()
                .tabItem {
                    Label("tab.favorites", systemImage: "star.fill")
                }
                .tag(Tab.favorites)

            SettingsView()
                .tabItem {
                    Label("tab.settings", systemImage: "gear")
                }
                .tag(Tab.settings)
        }
        // Inject into the environment so any descendant can use @EnvironmentObject
        .environmentObject(departuresViewModel)
    }
}

#Preview {
    ContentView()
}
