//
//  MyWaitTimeApp.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 13/11/2025.
//

import SwiftUI
import WatchConnectivity

@main
struct MyWaitTimeApp: App {

    init() {
        let session = WCManageriOS.shared

        let current = FavoritesManager.shared.favorites
        session.sendFavorites(current)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

