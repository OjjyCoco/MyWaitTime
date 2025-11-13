//
//  NetworksViewModel.swift
//  MyWaitTime
//
//  Created by Nathan Heckmann on 28/11/2025.
//

import Foundation
import Combine

class NetworksViewModel: ObservableObject {
    @Published var networks: [Network] = []
    @Published var searchText: String = ""

    // Get all the networks proposed by the API
    private let service = NetworksService()
    
    // Caching
    private var lastLoadedAt: Date?
    private let cacheTTL: TimeInterval = 600 // seconds
    private var cachedNetworksKey: String?
    private var cachedNetworks: [Network] = []

    func loadNetworks() async {

        let key = cachedNetworksKey

        // If cach is still valid, we use it again
        if let last = lastLoadedAt,
           Date().timeIntervalSince(last) < cacheTTL,
           cachedNetworksKey == key {
            self.networks = cachedNetworks
            return
        }

        do {
            let allNetworks = try await service.fetchNetworks()

            // Update state and cach
            self.networks = allNetworks
            self.cachedNetworks = allNetworks
            self.cachedNetworksKey = key
            self.lastLoadedAt = Date()

            print("[API] Réseaux récupérés : \(allNetworks.count) réseaux")
        } catch {
            // In error case, if we have valid cash we use it
            if !cachedNetworks.isEmpty,
               cachedNetworksKey == key {
                self.networks = cachedNetworks
            } else {
                print("Erreur récupération réseaux:", error)
            }
        }
    }
}
