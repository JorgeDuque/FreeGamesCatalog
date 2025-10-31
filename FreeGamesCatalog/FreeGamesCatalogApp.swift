//
//  FreeGamesCatalogApp.swift
//  FreeGamesCatalog
//
//  Created by Jorge Duque on 31/10/25.
//

import SwiftUI

@main
struct FreeGamesCatalogApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
