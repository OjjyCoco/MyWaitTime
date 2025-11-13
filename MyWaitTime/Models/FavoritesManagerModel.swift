//
//  FavoritesManagerModel.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 15/11/2025.
//

import Foundation
import Combine

class FavoritesManager: ObservableObject {

    static let shared = FavoritesManager()
    private let storageKey = "favorite_pairs"

    private let defaults = UserDefaults(suiteName: "group.com.nathanheckmann.MyWaitTime")!

    private var applyingRemoteUpdate = false

    @Published var favorites: [Favorite] = []

    private init() {
        load()
    }

    func toggleFavorite(_ fav: Favorite) {
        if favorites.contains(fav) {
            favorites.removeAll { $0 == fav }
        } else {
            favorites.append(fav)
        }
        save()
        #if os(iOS)
        if !applyingRemoteUpdate {
            WCManageriOS.shared.sendFavorites(favorites)
        }
        #endif
    }

    func isFavorite(_ fav: Favorite) -> Bool {
        favorites.contains(fav)
    }

    func replaceFavorites(_ newFavorites: [Favorite]) {
        applyingRemoteUpdate = true
        favorites = newFavorites
        save()
        applyingRemoteUpdate = false
    }

    // MARK: - Persistence (App Group)

    private func save() {
        let data = try? JSONEncoder().encode(favorites)
        defaults.set(data, forKey: storageKey)
    }

    private func load() {
        if let data = defaults.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode([Favorite].self, from: data) {
            favorites = saved
        } else {
            favorites = []
        }
    }
}
