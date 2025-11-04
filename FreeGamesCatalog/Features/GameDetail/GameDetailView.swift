//
//  GameDetailView.swift
//  FreeGamesCatalog
//
//  Created by Jorge Duque on 31/10/25.
//

// Game detail view

import SwiftUI

struct GameDetailView: View {
    @Environment(\.dismiss) private var dismiss

    let game: GameViewData
    @State private var current: GameViewData
    @State private var showEdit = false
    @State private var showError = false
    @State private var errorMessage = ""

    private let corner: CGFloat = 16
    private let cardPad: CGFloat = 12

    // MARK: - Init
    
    init(game: GameViewData) {
        self.game = game
        _current = State(initialValue: game)
    }

    // MARK: - Body
    
    var body: some View {
        let repo = GameRepository(container: PersistenceController.shared.container)

        ScrollView {
            VStack(spacing: 16) {
                ZStack(alignment: .bottomLeading) {
                    AsyncImage(url: URL(string: current.thumbnail)) { phase in
                        switch phase {
                        case .success(let img): img.resizable().scaledToFill()
                        default:
                            LinearGradient(
                                colors: [.gray.opacity(0.25), .gray.opacity(0.05)],
                                startPoint: .top, endPoint: .bottom
                            )
                        }
                    }
                    .frame(height: 220)
                    .frame(maxWidth: .infinity)
                    .clipped()

                    LinearGradient(
                        colors: [.clear, .black.opacity(0.55)],
                        startPoint: .top, endPoint: .bottom
                    )
                    .frame(height: 120)
                    .frame(maxWidth: .infinity, alignment: .bottom)
                    .allowsHitTesting(false)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(current.title)
                            .font(.title.bold())
                            .foregroundStyle(.white)
                            .shadow(radius: 3)

                        HStack(spacing: 8) {
                            DetailChip(text: current.genre)
                            DetailChip(text: current.platform)
                        }
                    }
                    .padding()
                }
                .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
                .padding(.horizontal)

                // Summary
                VStack(alignment: .leading, spacing: 12) {
                    Text("Summary").font(.headline)
                    Text(current.summary)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }
                .detailCardBackground(padding: cardPad, corner: corner)
                .padding(.horizontal)

                // Metadata
                VStack(alignment: .leading, spacing: 10) {
                    detailRow("Publisher", current.publisher)
                    detailRow("Developer", current.developer)
                    if let date = current.releaseDate {
                        detailRow("Release Date", date.formatted(date: .abbreviated, time: .omitted))
                    }
                    if let url = URL(string: current.profileURL) {
                        Link(destination: url) {
                            Label("View on FreeToGame", systemImage: "arrow.up.forward.app")
                        }
                        .font(.subheadline)
                    }
                    if current.isDeletedLogically {
                        Label("This record is marked as deleted", systemImage: "trash")
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .padding(.top, 4)
                    }
                }
                .detailCardBackground(padding: cardPad, corner: corner)
                .padding(.horizontal)

                Spacer(minLength: 24)
            }
            .padding(.top)
        }
        .background(
            LinearGradient(
                colors: [Color(.systemBackground), Color(.secondarySystemBackground)],
                startPoint: .top, endPoint: .bottom
            ).ignoresSafeArea()
        )
        .navigationTitle("Details")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Edit") { showEdit = true }
                // Logical Delete
                Button(role: .destructive) {
                    do {
                        try repo.logicalDelete(id: current.id)
                        dismiss()
                    } catch {
                        errorMessage = error.localizedDescription
                        showError = true
                    }
                } label: { Image(systemName: "trash") }
                .disabled(current.isDeletedLogically)
            }
        }
        // Edit game
        .sheet(isPresented: $showEdit) {
            EditGameView(game: current) { updated in
                do {
                    try repo.update(updated)
                    current = updated
                } catch {
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
        .alert("Error", isPresented: $showError) {
            Button("OK") { showError = false }
        } message: {
            Text(errorMessage)
        }
    }

    // MARK: - Helpers

    @ViewBuilder
    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value)
        }
        .font(.subheadline)
    }
}

private struct DetailChip: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.caption)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.thinMaterial)
            .clipShape(Capsule())
            .foregroundStyle(.white)
    }
}

private struct DetailCardBackgroundModifier: ViewModifier {
    let padding: CGFloat
    let corner: CGFloat
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            .shadow(radius: 2, y: 1)
    }
}

private extension View {
    func detailCardBackground(padding: CGFloat, corner: CGFloat) -> some View {
        modifier(DetailCardBackgroundModifier(padding: padding, corner: corner))
    }
}
