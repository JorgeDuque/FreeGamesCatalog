//
//  FreeGamesCatalogApp.swift
//  FreeGamesCatalog
//
//  Created by Jorge Duque on 31/10/25.
//

import SwiftUI

@main
struct FreeGamesCatalogApp: App {
    // Shared Core Data stack
    let persistence = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            StartupView()
                .environmentObject(persistence)
                .environment(\.managedObjectContext, persistence.container.viewContext)
        }
    }
}
