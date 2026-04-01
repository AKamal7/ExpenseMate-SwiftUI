//
//  DashboardSummary.swift
//  AnalyticsKit
//
//  Created by ahmedkamal on 23/03/2026.
//

import Foundation
import CoreKit

public struct DashboardSummary {
    public let monthlyTotal: Decimal
    public let averagePerDay: Decimal
    public let topCategory: CategoryExpenseSummary?
    public let categoryBreakdown: [CategoryExpenseSummary]
    public let dailyTrend: [DailyExpensePoint]
    public let recentExpenses: [Expense]

    public init(
        monthlyTotal: Decimal,
        averagePerDay: Decimal,
        topCategory: CategoryExpenseSummary?,
        categoryBreakdown: [CategoryExpenseSummary],
        dailyTrend: [DailyExpensePoint],
        recentExpenses: [Expense]
    ) {
        self.monthlyTotal = monthlyTotal
        self.averagePerDay = averagePerDay
        self.topCategory = topCategory
        self.categoryBreakdown = categoryBreakdown
        self.dailyTrend = dailyTrend
        self.recentExpenses = recentExpenses
    }
}
