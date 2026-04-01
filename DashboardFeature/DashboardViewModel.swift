//
//  DashboardViewModel.swift
//  DashboardFeature
//
//  Created by ahmedkamal on 23/03/2026.
//

import Foundation
import Combine
import CoreKit
import AnalyticsKit

public final class DashboardViewModel: ObservableObject {
    @Published private(set) var summary: DashboardSummary?
    @Published var selectedMonth: Date = Date()

    private let expensesRepository: ExpensesRepository
    private let categoriesRepository: CategoriesRepository
    private let analyticsService: ExpenseAnalyticsServing
    private var cancellables = Set<AnyCancellable>()

    public init(
        expensesRepository: ExpensesRepository,
        categoriesRepository: CategoriesRepository,
        analyticsService: ExpenseAnalyticsServing
    ) {
        self.expensesRepository = expensesRepository
        self.categoriesRepository = categoriesRepository
        self.analyticsService = analyticsService

        Publishers.CombineLatest3(
            expensesRepository.expensesPublisher,
            categoriesRepository.categoriesPublisher,
            $selectedMonth
        )
        .receive(on: DispatchQueue.main)
        .map { [analyticsService] expenses, categories, selectedMonth in
            analyticsService.makeDashboardSummary(
                expenses: expenses,
                categories: categories,
                month: selectedMonth
            )
        }
        .sink { [weak self] summary in
            self?.summary = summary
        }
        .store(in: &cancellables)
    }

    func goToPreviousMonth() {
        if let previous = Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) {
            selectedMonth = previous
        }
    }

    func goToNextMonth() {
        if let next = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth) {
            selectedMonth = next
        }
    }

    func categoryColorHex(for summary: CategoryExpenseSummary) -> String {
        summary.colorHex
    }
}
