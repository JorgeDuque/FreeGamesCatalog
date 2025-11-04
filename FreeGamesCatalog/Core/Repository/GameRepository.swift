//
//  GameRepository.swift
//  FreeGamesCatalog
//
//  Created by Jorge Duque on 31/10/25.
//

import Foundation
import CoreData

// Data model for SwiftUI views
struct GameViewData: Identifiable, Equatable, Hashable {
    let id: Int
    var title: String
    var thumbnail: String
    var summary: String
    var genre: String
    var platform: String
    var developer: String
    var publisher: String
    var releaseDate: Date?
    var profileURL: String
    var isDeletedLogically: Bool
}

// Protocol for defining repository methods
protocol GameRepositoryProtocol {
    func syncAllGames() async throws
    func fetchGames(matching query: String?, includeDeleted: Bool) throws -> [GameViewData]
    func allCategories() throws -> [String]
    func update(_ game: GameViewData) throws
    func logicalDelete(id: Int) throws
}

final class GameRepository: GameRepositoryProtocol {
    private let container: NSPersistentContainer
    private let service: GameServiceProtocol

    // MARK: - Init
    
    init(container: NSPersistentContainer, service: GameServiceProtocol = GameService()) {
        self.container = container
        self.service = service
    }

    // MARK: - Sync
    
    // Download the full FreeToGame catalog from the API and insert it into core data
    func syncAllGames() async throws {
        let dtos = try await service.fetchAllGames()
        let context = container.newBackgroundContext()

        try await context.perform {
            for dto in dtos {
                // Fetch existing entry by id
                let fetch: NSFetchRequest<NSManagedObject> = NSFetchRequest(entityName: "GameEntity")
                fetch.fetchLimit = 1
                fetch.predicate = NSPredicate(format: "id == %d", dto.id)
                let existing = try context.fetch(fetch).first

                // Insert or update
                let obj = existing ?? NSEntityDescription.insertNewObject(forEntityName: "GameEntity", into: context)

                obj.setValue(Int64(dto.id), forKey: "id")
                obj.setValue(dto.title, forKey: "title")
                obj.setValue(dto.thumbnail, forKey: "thumbnail")
                obj.setValue(dto.summary, forKey: "summary")
                obj.setValue(dto.genre, forKey: "genre")
                obj.setValue(dto.platform, forKey: "platform")
                obj.setValue(dto.developer, forKey: "developer")
                obj.setValue(dto.publisher, forKey: "publisher")
                obj.setValue(dto.freetogame_profile_url, forKey: "profileURL")
                obj.setValue(Self.parseDate(dto.release_date), forKey: "releaseDate")

                // If it's a new record, set defaults
                if obj.value(forKey: "isDeletedLogically") == nil {
                    obj.setValue(false, forKey: "isDeletedLogically")
                }

                obj.setValue(Date(), forKey: "lastUpdated")
            }

            try context.save()
        }
    }

    // MARK: - Fetching
    
    // Get games from Core Data on search
    func fetchGames(matching query: String?, includeDeleted: Bool) throws -> [GameViewData] {
        let ctx = container.viewContext
        let req = NSFetchRequest<NSManagedObject>(entityName: "GameEntity")

        var predicates: [NSPredicate] = []

        if let raw = query?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty {
            let pTitle     = NSPredicate(format: "title     CONTAINS[c] %@", raw)
            let pGenre     = NSPredicate(format: "genre     CONTAINS[c] %@", raw)
            let pPlatform  = NSPredicate(format: "platform  CONTAINS[c] %@", raw)
            let pPublisher = NSPredicate(format: "publisher CONTAINS[c] %@", raw)
            let textOr = NSCompoundPredicate(orPredicateWithSubpredicates: [pTitle, pGenre, pPlatform, pPublisher])
            predicates.append(textOr)
        }

        if !includeDeleted {
            predicates.append(NSPredicate(format: "isDeletedLogically == NO"))
        }

        if !predicates.isEmpty {
            req.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        }

        req.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]

        let rows = try ctx.fetch(req)
        return rows.compactMap(Self.mapEntity(_:))
    }

    // Get categories from Core Data on search
    func allCategories() throws -> [String] {
        let ctx = container.viewContext
        let req = NSFetchRequest<NSDictionary>(entityName: "GameEntity")
        req.propertiesToFetch = ["genre"]
        req.resultType = .dictionaryResultType
        req.returnsDistinctResults = true
        let dicts = try ctx.fetch(req)
        let genres = dicts.compactMap { $0["genre"] as? String }
        return genres.sorted()
    }

    // MARK: - Update & Logical Delete
    
    // Save edits from the edit screen
    func update(_ game: GameViewData) throws {
        let ctx = container.viewContext
        let req = NSFetchRequest<NSManagedObject>(entityName: "GameEntity")
        req.fetchLimit = 1
        req.predicate = NSPredicate(format: "id == %d", game.id)
        guard let obj = try ctx.fetch(req).first else { return }

        obj.setValue(game.title, forKey: "title")
        obj.setValue(game.summary, forKey: "summary")
        obj.setValue(game.genre, forKey: "genre")
        obj.setValue(Date(), forKey: "lastUpdated")

        try ctx.save()
    }

    // Soft delete item from detail view screen
    func logicalDelete(id: Int) throws {
        let ctx = container.viewContext
        let req = NSFetchRequest<NSManagedObject>(entityName: "GameEntity")
        req.fetchLimit = 1
        req.predicate = NSPredicate(format: "id == %d", id)
        if let obj = try ctx.fetch(req).first {
            obj.setValue(true, forKey: "isDeletedLogically")
            try ctx.save()
        }
    }

    // MARK: - Helpers
    
    private static func mapEntity(_ o: NSManagedObject) -> GameViewData? {
        GameViewData(
            id: Int((o.value(forKey: "id") as? Int64) ?? 0),
            title: o.value(forKey: "title") as? String ?? "",
            thumbnail: o.value(forKey: "thumbnail") as? String ?? "",
            summary: o.value(forKey: "summary") as? String ?? "",
            genre: o.value(forKey: "genre") as? String ?? "",
            platform: o.value(forKey: "platform") as? String ?? "",
            developer: o.value(forKey: "developer") as? String ?? "",
            publisher: o.value(forKey: "publisher") as? String ?? "",
            releaseDate: o.value(forKey: "releaseDate") as? Date,
            profileURL: o.value(forKey: "profileURL") as? String ?? "",
            isDeletedLogically: (o.value(forKey: "isDeletedLogically") as? Bool) ?? false
        )
    }

    private static func parseDate(_ s: String) -> Date? {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f.date(from: s)
    }
}

