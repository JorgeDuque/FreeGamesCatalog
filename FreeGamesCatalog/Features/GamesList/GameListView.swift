//
//  GameListView.swift
//  FreeGamesCatalog
//
//  Created by Jorge Duque on 31/10/25.
//

// Searchable game list view

import SwiftUI

struct GameListView: View {
    @StateObject private var vm: GameListViewModel

    // MARK: - Init
    
    init(repo: GameRepository) {
        _vm = StateObject(wrappedValue: GameListViewModel(repo: repo))
    }

    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {

                    // Results header
                    if !vm.searchText.isEmpty || vm.includeDeleted {
                        HStack {
                            Text("\(vm.games.count) result\(vm.games.count == 1 ? "" : "s")")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Spacer()
                            if !vm.searchText.isEmpty {
                                Button("Clear") {
                                    vm.searchText = ""
                                    vm.performSearch()
                                }
                                .font(.subheadline)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 6)
                    }

                    if vm.games.isEmpty {
                        // Empty state when no matches
                        VStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 42))
                                .foregroundStyle(.secondary)
                            if vm.searchText.isEmpty {
                                Text("No games yet")
                                    .font(.headline)
                                Text("Try syncing again from the Startup screen.")
                                    .foregroundStyle(.secondary)
                                    .font(.subheadline)
                            } else {
                                Text("No results for “\(vm.searchText)”")
                                    .font(.headline)
                                Text("Try a different title, category, platform or publisher.")
                                    .foregroundStyle(.secondary)
                                    .font(.subheadline)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 280)
                        .padding(.horizontal)
                    } else {
                        // Results list
                        LazyVStack(spacing: 12) {
                            ForEach(vm.games) { game in
                                NavigationLink(value: game) {
                                    // Row Layout
                                    HStack(spacing: 12) {
                                        AsyncImage(url: URL(string: game.thumbnail)) { phase in
                                            switch phase {
                                            case .success(let img): img.resizable().scaledToFill()
                                            default:
                                                ZStack {
                                                    LinearGradient(colors: [.gray.opacity(0.2), .gray.opacity(0.05)],
                                                                   startPoint: .top, endPoint: .bottom)
                                                    Image(systemName: "gamecontroller")
                                                        .imageScale(.large)
                                                        .opacity(0.35)
                                                }
                                            }
                                        }
                                        .frame(width: 92, height: 68)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))

                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(game.title)
                                                .font(.headline)
                                                .lineLimit(2)

                                            HStack(spacing: 6) {
                                                Text(game.genre)
                                                    .font(.caption)
                                                    .padding(.horizontal, 10).padding(.vertical, 6)
                                                    .background(.thinMaterial).clipShape(Capsule())
                                                Text(game.platform)
                                                    .font(.caption)
                                                    .padding(.horizontal, 10).padding(.vertical, 6)
                                                    .background(.thinMaterial).clipShape(Capsule())
                                            }
                                            .lineLimit(1)

                                            if game.isDeletedLogically {
                                                Label("Deleted", systemImage: "trash")
                                                    .font(.caption2)
                                                    .foregroundStyle(.red)
                                            }
                                        }

                                        Spacer(minLength: 0)
                                        Image(systemName: "chevron.right")
                                            .foregroundStyle(.tertiary)
                                    }
                                    .padding(12)
                                    .background(.ultraThinMaterial)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    .shadow(radius: 2, y: 1)
                                    .padding(.horizontal)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.top, 8)
                        }
                    }
                }
            }
            .background(
                LinearGradient(
                    colors: [Color(.systemBackground), Color(.secondarySystemBackground)],
                    startPoint: .top, endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Free Game Catalog")
            .toolbar {
                // Toggle to show logically deleted items on demand
                ToolbarItem(placement: .topBarTrailing) {
                    Toggle("Show deleted", isOn: $vm.includeDeleted)
                        .labelsHidden()
                        .onChange(of: vm.includeDeleted) { _, _ in vm.performSearch() }
                }
            }
            .searchable(text: $vm.searchText,
                        placement: .navigationBarDrawer,
                        prompt: "Search by title, category, platform, publisher")
            // Run search when user taps the keyboard search button
            .onSubmit(of: .search) { vm.performSearch() }
            // Live-update while typing
            .onChange(of: vm.searchText) { _, _ in vm.performSearch() }
            // Show suggestions when the field is empty
            .searchSuggestions {
                if vm.searchText.isEmpty {
                    ForEach(vm.categories, id: \.self) { cat in
                        Text(cat).searchCompletion(cat)
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .task { await vm.loadInitial() }
            .navigationDestination(for: GameViewData.self) { game in
                GameDetailView(game: game)
            }
        }
    }
}
