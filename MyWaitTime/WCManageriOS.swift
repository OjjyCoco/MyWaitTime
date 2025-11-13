//
//  WCManageriOS.swift
//  MyWaitTime (iOS target)
//
//  Created by Assistant on 20/11/2025.
//

import Foundation
import WatchConnectivity

class WCManageriOS: NSObject, WCSessionDelegate {

    static let shared = WCManageriOS()

    private override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
    }

    // Envoie l’état courant des favoris à la montre (dernier état)
    func sendFavorites(_ favorites: [Favorite]) {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default

        #if os(iOS)
        // Only available on iOS
        print("activationState", session.activationState.rawValue)
        print("isPaired", session.isPaired)
        print("isWatchAppInstalled", session.isWatchAppInstalled)
        guard session.activationState == .activated,
              session.isPaired,
              session.isWatchAppInstalled else {
            return
        }
        #else
        // On watchOS, just ensure the session is activated
        guard session.activationState == .activated else {
            return
        }
        #endif

        do {
            let data = try JSONEncoder().encode(favorites)
            let context: [String: Any] = ["favoritesData": data]
            try session.updateApplicationContext(context)
            print("[WC iOS] Sent favorites (\(favorites.count)) via application context")
        } catch {
            print("[WC iOS] Failed to send favorites:", error)
        }
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        // print("[WC iOS] activationDidCompleteWith:", activationState, error?.localizedDescription ?? "nil")
        Task { @MainActor in
            print("isWatchAppInstalled ", session.isWatchAppInstalled)
            if activationState == .activated {
                if session.isWatchAppInstalled {
                    print("/ ✅ WatchApp is installed //+++")
                }
            }
        }
    }

    func sessionDidBecomeInactive(_ session: WCSession) {
        // No-op
    }

    func sessionDidDeactivate(_ session: WCSession) {
        // Re-activate if needed
        session.activate()
    }
}
