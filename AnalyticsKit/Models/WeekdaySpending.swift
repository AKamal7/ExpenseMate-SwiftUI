//
//  WeekdaySpending.swift
//  AnalyticsKit
//
//  Created by ahmedkamal on 25/03/2026.
//

import Foundation

public struct WeekdaySpending: Identifiable {
    public let id = UUID()
    public let weekday: Int // 1 = Sunday ... 7 = Saturday
    public let total: Decimal

    public var title: String {
        let symbols = Calendar.current.shortWeekdaySymbols
        return symbols[weekday - 1]
    }
}
