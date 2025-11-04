//
//  GameService.swift
//  FreeGamesCatalog
//
//  Created by Jorge Duque on 31/10/25.
//

// Fetch the full catalog from the FreeToGame public API

import Foundation

protocol GameServiceProtocol {
    func fetchAllGames() async throws -> [GameDTO]
}

// URLSession
struct GameService: GameServiceProtocol {
    func fetchAllGames() async throws -> [GameDTO] {
        let url = URL(string: "https://www.freetogame.com/api/games")!
        var request = URLRequest(url: url)
        request.timeoutInterval = 30

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoder = JSONDecoder()
        return try decoder.decode([GameDTO].self, from: data)
    }
}

