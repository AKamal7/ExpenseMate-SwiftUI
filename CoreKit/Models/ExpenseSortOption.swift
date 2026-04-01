//
//  ExpenseSortOption.swift
//  CoreKit
//
//  Created by ahmedkamal on 17/03/2026.
//

import Foundation

public enum ExpenseSortOption: String, CaseIterable, Identifiable {
    case newest
    case oldest
    case highestAmount
    case lowestAmount

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .newest: return "Newest"
        case .oldest: return "Oldest"
        case .highestAmount: return "Highest Amount"
        case .lowestAmount: return "Lowest Amount"
        }
    }
}
