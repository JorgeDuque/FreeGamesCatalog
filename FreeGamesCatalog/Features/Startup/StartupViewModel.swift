//
//  StartupViewModel.swift
//  FreeGamesCatalog
//
//  Created by Jorge Duque on 31/10/25.
//

// Trigger the initial sync on app launch

import Foundation

@MainActor
final class StartupViewModel: ObservableObject {
    // True while syncing
    @Published var isSyncing = true
    @Published var errorMessage: String?

    private let repo: GameRepository

    init(repo: GameRepository) {
        self.repo = repo
    }

    func onAppear() {
        Task {
            do {
                // Download the full FreeToGame catalog from the API and insert it into core data
                try await repo.syncAllGames()
                isSyncing = false
            } catch {
                errorMessage = error.localizedDescription
                isSyncing = false
            }
        }
    }
}
