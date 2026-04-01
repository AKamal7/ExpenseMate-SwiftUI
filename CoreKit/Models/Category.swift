//
//  Category.swift
//  CoreKit
//
//  Created by ahmedkamal on 17/03/2026.
//

import Foundation

public struct Category: Identifiable {
    public let id: UUID
    public let name: String
    public let icon: String
    public let colorHex: String

    public init(
        id: UUID,
        name: String,
        icon: String,
        colorHex: String
    ) {
        self.id = id
        self.name = name
        self.icon = icon
        self.colorHex = colorHex
    }
}
