//
//  Expense.swift
//  CoreKit
//
//  Created by ahmedkamal on 17/03/2026.
//

import Foundation

public struct Expense: Identifiable {
    public let id: UUID
    public let amount: Decimal
    public let categoryId: UUID
    public let date: Date
    public let note: String?
    public let createdAt: Date

    public init(
        id: UUID,
        amount: Decimal,
        categoryId: UUID,
        date: Date,
        note: String?,
        createdAt: Date
    ) {
        self.id = id
        self.amount = amount
        self.categoryId = categoryId
        self.date = date
        self.note = note
        self.createdAt = createdAt
    }
}
