//
//  GameListViewModel.swift
//  FreeGamesCatalog
//
//  Created by Jorge Duque on 31/10/25.
//

// View Model for the searchable list

import Foundation

@MainActor
final class GameListViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var includeDeleted = false
    @Published private(set) var games: [GameViewData] = []
    @Published private(set) var categories: [String] = []

    private let repo: GameRepository

    init(repo: GameRepository) {
        self.repo = repo
    }

    // Initial load
    func loadInitial() async {
        await refresh()
    }

    // Refresh categories and results
    func refresh() async {
        do {
            categories = try repo.allCategories()
            games = try repo.fetchGames(matching: nil, includeDeleted: includeDeleted)
        } catch {
            print("Fetch error:", error)
        }
    }

    // Apply current search text
    func performSearch() {
        do {
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            if q.isEmpty {
                games = try repo.fetchGames(matching: nil, includeDeleted: includeDeleted)
            } else {
                games = try repo.fetchGames(matching: q, includeDeleted: includeDeleted)
            }
        } catch {
            print("Search error:", error)
        }
    }
}

