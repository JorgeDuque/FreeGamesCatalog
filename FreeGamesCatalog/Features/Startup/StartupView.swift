//
//  StartupView.swift
//  FreeGamesCatalog
//
//  Created by Jorge Duque on 31/10/25.
//

// Loader screen at launch that shows progress while the repository syncs data to Core Data

import SwiftUI

struct StartupView: View {
    @EnvironmentObject private var persistence: PersistenceController
    @StateObject private var viewModel: StartupViewModel

    // MARK: - Init
    
    // Create the repository from the shared Core Data container
    init() {
        let repo = GameRepository(container: PersistenceController.shared.container)
        _viewModel = StateObject(wrappedValue: StartupViewModel(repo: repo))
    }

    // MARK: - Body
    
    var body: some View {
        Group {
            // Show a spinner while syncing
            if viewModel.isSyncing {
                VStack(spacing: 12) {
                    ProgressView("Downloading catalog…")
                        .progressViewStyle(.circular)
                    Text("This will happen only once on first launch.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                // Navigate to the main list after syncing
                .task { viewModel.onAppear() }

            } else {
                // Show the local list after sync finishes or fails
                GameListView(repo: GameRepository(container: persistence.container))
            }
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}

