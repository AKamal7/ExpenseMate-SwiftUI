//
//  ReportsSummary.swift
//  AnalyticsKit
//
//  Created by ahmedkamal on 25/03/2026.
//

import Foundation
import CoreKit

public struct ReportsSummary {
    public let currentMonthTotal: Decimal
    public let previousMonthTotal: Decimal
    public let difference: Decimal
    public let percentageChange: Double

    public let highestSpendingDay: DailyExpensePoint?
    public let mostExpensiveWeekday: WeekdaySpending?

    public let categoryBreakdown: [CategoryExpenseSummary]
    public let categoryChanges: [CategoryChange]

    public let weekdaySpending: [WeekdaySpending]
    public let topExpenses: [Expense]

    public init(
        currentMonthTotal: Decimal,
        previousMonthTotal: Decimal,
        difference: Decimal,
        percentageChange: Double,
        highestSpendingDay: DailyExpensePoint?,
        mostExpensiveWeekday: WeekdaySpending?,
        categoryBreakdown: [CategoryExpenseSummary],
        categoryChanges: [CategoryChange],
        weekdaySpending: [WeekdaySpending],
        topExpenses: [Expense]
    ) {
        self.currentMonthTotal = currentMonthTotal
        self.previousMonthTotal = previousMonthTotal
        self.difference = difference
        self.percentageChange = percentageChange
        self.highestSpendingDay = highestSpendingDay
        self.mostExpensiveWeekday = mostExpensiveWeekday
        self.categoryBreakdown = categoryBreakdown
        self.categoryChanges = categoryChanges
        self.weekdaySpending = weekdaySpending
        self.topExpenses = topExpenses
    }
}
