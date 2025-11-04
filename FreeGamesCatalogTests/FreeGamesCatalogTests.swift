//
//  FreeGamesCatalogTests.swift
//  FreeGamesCatalogTests
//
//  Created by Jorge Duque on 31/10/25.
//

import XCTest
@testable import FreeGamesCatalog

final class FreeGamesCatalogTests: XCTestCase {

    // MARK: - DTO decoding test
    
    // Verify the sample JSON decodes correctly
    func test_decodesGameDTO_fromFixture() throws {
        let url = Bundle(for: Self.self).url(forResource: "sample", withExtension: "json")!
        let data = try Data(contentsOf: url)

        let items = try JSONDecoder().decode([GameDTO].self, from: data)

        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items.first?.title, "Overwatch 2")
        XCTAssertEqual(items.first?.summary, "Team-based shooter.")
    }

    // MARK: - Repository and core data integration
    
    // Verify the full repository flow (download data, save to core data and fetch)
    func test_inMemoryCoreData_syncAndFetch() async throws {
        // Use the in-memory Core Data stack
        let persistence = PersistenceController(inMemory: true)

        // Stub
        let stubService = StubService()
        let repo = GameRepository(container: persistence.container, service: stubService)

        // Sync save one game into core data
        try await repo.syncAllGames()

        // Fetch one game
        let results = try repo.fetchGames(matching: "overwatch", includeDeleted: false)
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.title, "Overwatch 2")
        XCTAssertFalse(results.first!.isDeletedLogically)
    }
}

// MARK: - Fake API

private struct StubService: GameServiceProtocol {
    func fetchAllGames() async throws -> [GameDTO] {
        [
            GameDTO(
                id: 1,
                title: "Overwatch 2",
                thumbnail: "https://example.com/thumb.jpg",
                summary: "Team-based shooter.",
                genre: "Shooter",
                platform: "PC",
                developer: "Blizzard",
                publisher: "Blizzard",
                release_date: "2022-10-04",
                freetogame_profile_url: "https://www.freetogame.com/overwatch-2"
            )
        ]
    }
}

