//
//  ExpenseFilter.swift
//  CoreKit
//
//  Created by ahmedkamal on 17/03/2026.
//

import Foundation

public struct ExpenseFilter: Equatable {
    public var categoryId: UUID?
    public var startDate: Date?
    public var endDate: Date?
    public var minAmount: Decimal?
    public var maxAmount: Decimal?
    public var sortOption: ExpenseSortOption

    public init(
        categoryId: UUID? = nil,
        startDate: Date? = nil,
        endDate: Date? = nil,
        minAmount: Decimal? = nil,
        maxAmount: Decimal? = nil,
        sortOption: ExpenseSortOption = .newest
    ) {
        self.categoryId = categoryId
        self.startDate = startDate
        self.endDate = endDate
        self.minAmount = minAmount
        self.maxAmount = maxAmount
        self.sortOption = sortOption
    }
}
