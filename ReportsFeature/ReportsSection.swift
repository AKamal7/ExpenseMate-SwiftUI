//
//  ReportsSection.swift
//  ReportsFeature
//
//  Created by ahmedkamal on 25/03/2026.
//

import Foundation

public enum ReportsSection: String, CaseIterable {
    case overview
    case categories
    case trends

    public var title: String {
        switch self {
        case .overview: return "Overview"
        case .categories: return "Categories"
        case .trends: return "Trends"
        }
    }
}
