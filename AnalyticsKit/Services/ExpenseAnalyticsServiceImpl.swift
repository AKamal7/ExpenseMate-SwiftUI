//
//  ExpenseAnalyticsServiceImpl.swift
//  AnalyticsKit
//
//  Created by ahmedkamal on 23/03/2026.
//

import Foundation
import CoreKit


public final class ExpenseAnalyticsService: ExpenseAnalyticsServing {
    public init() {}

    public func makeDashboardSummary(
        expenses: [Expense],
        categories: [CoreKit.Category],
        month: Date
    ) -> DashboardSummary {
        let calendar = Calendar.current

        let monthExpenses = expenses.filter {
            calendar.isDate($0.date, equalTo: month, toGranularity: .month) &&
            calendar.isDate($0.date, equalTo: month, toGranularity: .year)
        }

        let monthlyTotal = monthExpenses.reduce(Decimal.zero) { $0 + $1.amount }

        let daysElapsed = max(1, calendar.component(.day, from: month))
        let isCurrentMonth =
            calendar.isDate(month, equalTo: Date(), toGranularity: .month) &&
            calendar.isDate(month, equalTo: Date(), toGranularity: .year)

        let divisor = isCurrentMonth
            ? daysElapsed
            : (calendar.range(of: .day, in: .month, for: month)?.count ?? 30)

        let averagePerDay = divisor > 0 ? monthlyTotal / Decimal(divisor) : .zero

        let groupedByCategory = Dictionary(grouping: monthExpenses, by: \.categoryId)

        let categoryBreakdown: [CategoryExpenseSummary] = groupedByCategory.compactMap { categoryId, items in
            guard let category = categories.first(where: { $0.id == categoryId }) else { return nil }

            let total = items.reduce(Decimal.zero) { $0 + $1.amount }
            let percentage: Double

            if monthlyTotal > 0 {
                let totalDouble = NSDecimalNumber(decimal: total).doubleValue
                let monthlyDouble = NSDecimalNumber(decimal: monthlyTotal).doubleValue
                percentage = (totalDouble / monthlyDouble) * 100
            } else {
                percentage = 0
            }

            return CategoryExpenseSummary(
                id: category.id,
                categoryName: category.name,
                icon: category.icon,
                colorHex: category.colorHex,
                total: total,
                percentage: percentage
            )
        }
        .sorted { $0.total > $1.total }

        let topCategory = categoryBreakdown.first
        let dailyTrend = makeDailyTrend(from: monthExpenses, month: month)
        let recentExpenses = Array(monthExpenses.sorted { $0.date > $1.date }.prefix(5))

        return DashboardSummary(
            monthlyTotal: monthlyTotal,
            averagePerDay: averagePerDay,
            topCategory: topCategory,
            categoryBreakdown: categoryBreakdown,
            dailyTrend: dailyTrend,
            recentExpenses: recentExpenses
        )
    }

    private func makeDailyTrend(from expenses: [Expense], month: Date) -> [DailyExpensePoint] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: expenses) { calendar.startOfDay(for: $0.date) }

        return grouped
            .map { date, items in
                DailyExpensePoint(
                    date: date,
                    total: items.reduce(Decimal.zero) { $0 + $1.amount }
                )
            }
            .sorted { $0.date < $1.date }
    }
    
    public func makeReportsSummary(
        expenses: [Expense],
        categories: [CoreKit.Category],
        month: Date
    ) -> ReportsSummary {

        let calendar = Calendar.current

        // MARK: Current month
        let currentMonthExpenses = expenses.filter {
            calendar.isDate($0.date, equalTo: month, toGranularity: .month) &&
            calendar.isDate($0.date, equalTo: month, toGranularity: .year)
        }

        let currentTotal = currentMonthExpenses.reduce(Decimal.zero) { $0 + $1.amount }

        // MARK: Previous month
        let previousMonth = calendar.date(byAdding: .month, value: -1, to: month)!

        let previousMonthExpenses = expenses.filter {
            calendar.isDate($0.date, equalTo: previousMonth, toGranularity: .month) &&
            calendar.isDate($0.date, equalTo: previousMonth, toGranularity: .year)
        }

        let previousTotal = previousMonthExpenses.reduce(Decimal.zero) { $0 + $1.amount }

        // MARK: Difference
        let difference = currentTotal - previousTotal

        let percentageChange: Double = {
            guard previousTotal != 0 else { return 0 }
            let diff = NSDecimalNumber(decimal: difference).doubleValue
            let prev = NSDecimalNumber(decimal: previousTotal).doubleValue
            return (diff / prev) * 100
        }()

        // MARK: Daily trend
        let dailyTrend = makeDailyTrend(from: currentMonthExpenses, month: month)
        let highestSpendingDay = dailyTrend.max { $0.total < $1.total }

        // MARK: Weekday spending
        let groupedByWeekday = Dictionary(grouping: currentMonthExpenses) {
            calendar.component(.weekday, from: $0.date)
        }

        let weekdaySpending = groupedByWeekday.map { key, value in
            WeekdaySpending(
                weekday: key,
                total: value.reduce(Decimal.zero) { $0 + $1.amount }
            )
        }.sorted { $0.weekday < $1.weekday }

        let mostExpensiveWeekday = weekdaySpending.max { $0.total < $1.total }

        // MARK: Category breakdown
        let groupedCurrent = Dictionary(grouping: currentMonthExpenses, by: \.categoryId)
        let groupedPrevious = Dictionary(grouping: previousMonthExpenses, by: \.categoryId)

        let categoryChanges: [CategoryChange] = groupedCurrent.compactMap { categoryId, currentItems in
            guard let category = categories.first(where: { $0.id == categoryId }) else { return nil }

            let currentTotal = currentItems.reduce(Decimal.zero) { $0 + $1.amount }
            let previousTotal = groupedPrevious[categoryId]?.reduce(Decimal.zero) { $0 + $1.amount } ?? 0

            return CategoryChange(
                id: category.id,
                name: category.name,
                icon: category.icon,
                colorHex: category.colorHex,
                currentTotal: currentTotal,
                previousTotal: previousTotal,
                difference: currentTotal - previousTotal
            )
        }
        .sorted { $0.currentTotal > $1.currentTotal }

        // MARK: Top expenses
        let topExpenses = Array(currentMonthExpenses.sorted { $0.amount > $1.amount }.prefix(5))

        return ReportsSummary(
            currentMonthTotal: currentTotal,
            previousMonthTotal: previousTotal,
            difference: difference,
            percentageChange: percentageChange,
            highestSpendingDay: highestSpendingDay,
            mostExpensiveWeekday: mostExpensiveWeekday,
            categoryBreakdown: [],
            categoryChanges: categoryChanges,
            weekdaySpending: weekdaySpending,
            topExpenses: topExpenses
        )
    }
}
