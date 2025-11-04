//
//  Theme.swift
//  FreeGamesCatalog
//
//  Created by Jorge Duque on 01/11/25.
//

import SwiftUI

enum AppTheme {
    static let corner: CGFloat = 16
    static let cardPadding: CGFloat = 12
}

struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(AppTheme.cardPadding)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.corner, style: .continuous))
            .shadow(radius: 2, y: 1)
    }
}

// MARK: - Extension

extension View {
    func cardBackground() -> some View { modifier(CardBackground()) }
    func chipStyle() -> some View {
        self.padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.thinMaterial)
            .clipShape(Capsule())
    }
}
