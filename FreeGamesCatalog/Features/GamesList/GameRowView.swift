//
//  GameRowView.swift
//  FreeGamesCatalog
//
//  Created by Jorge Duque on 01/11/25.
//

// Game row view

import SwiftUI

struct GameRowView: View {
    let game: GameViewData

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: game.thumbnail)) { phase in
                switch phase {
                case .success(let img): img.resizable().scaledToFill()
                default: ZStack {
                    LinearGradient(colors: [.gray.opacity(0.2), .gray.opacity(0.05)], startPoint: .top, endPoint: .bottom)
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
                    Text(game.genre).font(.caption).chipStyle()
                    Text(game.platform).font(.caption).chipStyle()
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
        .cardBackground()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(game.title), \(game.genre) on \(game.platform)")
    }
}
