//
//  ExpenseListSection.swift
//  ExpensesFeature
//
//  Created by ahmedkamal on 23/03/2026.
//

import Foundation
import CoreKit

struct ExpenseListSection: Identifiable {
    let id = UUID()
    let title: String
    let date: Date
    let items: [Expense]
}
