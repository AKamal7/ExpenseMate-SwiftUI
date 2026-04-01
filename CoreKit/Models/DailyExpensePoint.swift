//
//  DailyExpensePoint.swift
//  CoreKit
//
//  Created by ahmedkamal on 17/03/2026.
//

import Foundation

public struct DailyExpensePoint: Identifiable, Equatable {
    public let id = UUID()
    public let date: Date
    public let total: Decimal

    public init(date: Date, total: Decimal) {
        self.date = date
        self.total = total
    }
}
