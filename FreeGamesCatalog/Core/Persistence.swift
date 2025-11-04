//
//  Persistence.swift
//  FreeGamesCatalog
//
//  Created by Jorge Duque on 31/10/25.
//

// Shared Core Data stack

import CoreData

final class PersistenceController: ObservableObject {
    
    // Singleton
    static let shared = PersistenceController()

    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        for _ in 0..<10 {
            let newItem = Item(context: viewContext)
            newItem.timestamp = Date()
        }
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    // Main container that manages the core data model
    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
            container = NSPersistentContainer(name: "FreeGamesCatalog")
            if inMemory {
                container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
            }
            container.loadPersistentStores { _, error in
                if let error = error { fatalError("Unresolved error: \(error)") }
            }
            container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
            // Merge background changes to keep UI data in sync
            container.viewContext.automaticallyMergesChangesFromParent = true
    }
}
