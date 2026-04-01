//
//  ExpensesFilterViewModel.swift
//  ExpensesFeature
//
//  Created by ahmedkamal on 23/03/2026.
//

import Foundation
import CoreKit

 final class ExpensesFilterViewModel: ObservableObject {
    @Published var selectedCategoryId: UUID?
    @Published var startDate: Date?
    @Published var endDate: Date?
    @Published var minAmountText: String
    @Published var maxAmountText: String
    @Published var sortOption: ExpenseSortOption

    let categories: [CoreKit.Category]
    private let initialFilter: ExpenseFilter

     init(
        filter: ExpenseFilter,
        categories: [CoreKit.Category]
    ) {
        self.initialFilter = filter
        self.categories = categories
        self.selectedCategoryId = filter.categoryId
        self.startDate = filter.startDate
        self.endDate = filter.endDate
        self.minAmountText = filter.minAmount.map { "\($0)" } ?? ""
        self.maxAmountText = filter.maxAmount.map { "\($0)" } ?? ""
        self.sortOption = filter.sortOption
    }

    func buildFilter() -> ExpenseFilter {
        ExpenseFilter(
            categoryId: selectedCategoryId,
            startDate: startDate,
            endDate: endDate,
            minAmount: Decimal(string: minAmountText.replacingOccurrences(of: ",", with: ".")),
            maxAmount: Decimal(string: maxAmountText.replacingOccurrences(of: ",", with: ".")),
            sortOption: sortOption
        )
    }

    func reset() {
        selectedCategoryId = nil
        startDate = nil
        endDate = nil
        minAmountText = ""
        maxAmountText = ""
        sortOption = .newest
    }
}
