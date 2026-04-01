//
//  CategoryBreakdownChartStyle.swift
//  DashboardFeature
//
//  Created by ahmedkamal on 25/03/2026.
//

import Foundation

enum CategoryBreakdownChartStyle: String, CaseIterable {
    case pie
    case bars

    var title: String {
        switch self {
        case .pie: return "Pie"
        case .bars: return "Bars"
        }
    }

    var icon: String {
        switch self {
        case .pie: return "chart.pie.fill"
        case .bars: return "chart.bar.fill"
        }
    }
}
