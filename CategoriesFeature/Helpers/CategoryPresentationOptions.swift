//
//  CategoryPresentationOptions.swift
//  CategoriesFeature
//
//  Created by ahmedkamal on 19/03/2026.
//

import SwiftUI

enum CategoryPresentationOptions {
    static let icons: [String] = [
        "fork.knife",
        "car.fill",
        "house.fill",
        "bag.fill",
        "creditcard.fill",
        "gamecontroller.fill",
        "film.fill",
        "heart.fill",
        "gift.fill",
        "cart.fill",
        "airplane",
        "book.fill"
    ]

    static let colors: [String] = [
        "#007AFF",
        "#34C759",
        "#FF9500",
        "#FF3B30",
        "#AF52DE",
        "#FF2D55",
        "#5AC8FA",
        "#8E8E93"
    ]
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let r, g, b: UInt64
        switch hex.count {
        case 6:
            (r, g, b) = (int >> 16, int >> 8 & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (0, 122, 255)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: 1
        )
    }
}
