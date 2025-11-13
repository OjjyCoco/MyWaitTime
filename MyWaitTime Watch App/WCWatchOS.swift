//
//  WCManagerWatchOS.swift
//  MyWaitTimeWatch WatchKit Extension (watchOS target)
//
//  Created by Assistant on 20/11/2025.
//

import Foundation
import WatchConnectivity
import SwiftUI

class WCManagerWatchOS: NSObject, WCSessionDelegate {

    static let shared = WCManagerWatchOS()

    private override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        print("[WC watch] activationDidCompleteWith:", activationState, error?.localizedDescription ?? "nil")
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String : Any]) {
        guard let data = applicationContext["favoritesData"] as? Data else { return }
        do {
            let received = try JSONDecoder().decode([Favorite].self, from: data)
            DispatchQueue.main.async {
                FavoritesManager.shared.replaceFavorites(received)
            }
            print("[WC watch] Received favorites (\(received.count))")
        } catch {
            print("[WC watch] Failed to decode favorites:", error)
        }
    }
}

