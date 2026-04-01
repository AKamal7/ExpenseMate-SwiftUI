//
//  ExpenseAnalyticsServing.swift
//  AnalyticsKit
//
//  Created by ahmedkamal on 23/03/2026.
//

import Foundation
import CoreKit

public protocol ExpenseAnalyticsServing {
    func makeDashboardSummary(
        expenses: [Expense],
        categories: [CoreKit.Category],
        month: Date
    ) -> DashboardSummary

    func makeReportsSummary(
        expenses: [Expense],
        categories: [CoreKit.Category],
        month: Date
    ) -> ReportsSummary
}
