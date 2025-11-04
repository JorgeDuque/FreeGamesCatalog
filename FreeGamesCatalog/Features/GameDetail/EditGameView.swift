//
//  EditGameView.swift
//  FreeGamesCatalog
//
//  Created by Jorge Duque on 31/10/25.
//

// Edit game view

import SwiftUI

struct EditGameView: View {
    @Environment(\.dismiss) private var dismiss
    @State var game: GameViewData
    var onSave: (GameViewData) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Basics") {
                    TextField("Title", text: $game.title)
                    TextField("Genre", text: $game.genre)
                }
                Section("Summary") {
                    TextEditor(text: $game.summary)
                        .frame(minHeight: 120)
                }
            }
            .navigationTitle("Edit Game")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(game)
                        dismiss()
                    }
                }
            }
        }
    }
}

