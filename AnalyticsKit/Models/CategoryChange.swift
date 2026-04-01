//
//  CategoryChange.swift
//  AnalyticsKit
//
//  Created by ahmedkamal on 25/03/2026.
//

import Foundation

public struct CategoryChange: Identifiable {
    public let id: UUID
    public let name: String
    public let icon: String
    public let colorHex: String
    public let currentTotal: Decimal
    public let previousTotal: Decimal
    public let difference: Decimal
}
