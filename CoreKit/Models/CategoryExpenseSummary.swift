//
//  CategoryExpenseSummary.swift
//  CoreKit
//
//  Created by ahmedkamal on 17/03/2026.
//

import Foundation

public struct CategoryExpenseSummary: Identifiable, Equatable {
    public let id: UUID
    public let categoryName: String
    public let icon: String
    public let colorHex: String
    public let total: Decimal
    public let percentage: Double

    public init(
        id: UUID,
        categoryName: String,
        icon: String,
        colorHex: String,
        total: Decimal,
        percentage: Double
    ) {
        self.id = id
        self.categoryName = categoryName
        self.icon = icon
        self.colorHex = colorHex
        self.total = total
        self.percentage = percentage
    }
}
