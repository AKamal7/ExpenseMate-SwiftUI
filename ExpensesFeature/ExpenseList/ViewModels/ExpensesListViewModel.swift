//
//  ExpensesListViewModel.swift
//  ExpensesFeature
//
//  Created by ahmedkamal on 19/03/2026.
//

import Foundation
import Combine
import CoreKit

public final class ExpensesListViewModel: ObservableObject {
    @Published private(set) var expenses: [Expense] = []
    @Published private(set) var categoriesById: [UUID: CoreKit.Category] = [:]
    @Published private(set) var sections: [ExpenseListSection] = []
    @Published var filter = ExpenseFilter()
    @Published var errorMessage: String?
    
    let expensesRepository: ExpensesRepository
    let categoriesRepository: CategoriesRepository
    private var cancellables = Set<AnyCancellable>()

    public init(
        expensesRepository: ExpensesRepository,
        categoriesRepository: CategoriesRepository
    ) {
        self.expensesRepository = expensesRepository
        self.categoriesRepository = categoriesRepository

        expensesRepository.expensesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] expenses in
                self?.expenses = expenses
                self?.rebuildSections()
            }
            .store(in: &cancellables)

        categoriesRepository.categoriesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] categories in
                self?.categoriesById = Dictionary(
                    uniqueKeysWithValues: categories.map { ($0.id, $0) }
                )
                self?.rebuildSections()
            }
            .store(in: &cancellables)

        $filter
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.rebuildSections()
            }
            .store(in: &cancellables)
    }

    func applyFilter(_ filter: ExpenseFilter) {
        self.filter = filter
    }

    func categoryName(for expense: Expense) -> String {
        categoriesById[expense.categoryId]?.name ?? "Uncategorized"
    }

    func categoryIcon(for expense: Expense) -> String {
        categoriesById[expense.categoryId]?.icon ?? "questionmark.circle"
    }

    func categoryColorHex(for expense: Expense) -> String {
        categoriesById[expense.categoryId]?.colorHex ?? "#8E8E93"
    }

    func deleteExpense(at offsets: IndexSet, in section: ExpenseListSection) {
        for index in offsets {
            let id = section.items[index].id

            do {
                try expensesRepository.deleteExpense(id: id)
            } catch {
                errorMessage = (error as? LocalizedError)?.errorDescription ?? "Failed to delete expense."
            }
        }
    }

    func makeExpenseDetailsViewModel(for expense: Expense) -> ExpenseDetailsViewModel {
        ExpenseDetailsViewModel(
            expense: expense,
            expensesRepository: expensesRepository,
            categoriesRepository: categoriesRepository
        )
    }

    private func rebuildSections() {
        let filtered = applyFilters(to: expenses)
        let grouped = Dictionary(grouping: filtered) { startOfDay(for: $0.date) }

        let builtSections = grouped
            .map { date, items in
                ExpenseListSection(
                    title: sectionTitle(for: date),
                    date: date,
                    items: sort(items)
                )
            }
            .sorted { $0.date > $1.date }

        sections = builtSections
    }

    private func applyFilters(to expenses: [Expense]) -> [Expense] {
        expenses.filter { expense in
            if let categoryId = filter.categoryId, expense.categoryId != categoryId {
                return false
            }

            if let startDate = filter.startDate, expense.date < startOfDay(for: startDate) {
                return false
            }

            if let endDate = filter.endDate {
                let dayAfterEnd = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay(for: endDate)) ?? endDate
                if expense.date >= dayAfterEnd {
                    return false
                }
            }

            if let minAmount = filter.minAmount, expense.amount < minAmount {
                return false
            }

            if let maxAmount = filter.maxAmount, expense.amount > maxAmount {
                return false
            }

            return true
        }
    }

    private func sort(_ expenses: [Expense]) -> [Expense] {
        switch filter.sortOption {
        case .newest:
            return expenses.sorted { $0.date > $1.date }
        case .oldest:
            return expenses.sorted { $0.date < $1.date }
        case .highestAmount:
            return expenses.sorted { $0.amount > $1.amount }
        case .lowestAmount:
            return expenses.sorted { $0.amount < $1.amount }
        }
    }

    private func startOfDay(for date: Date) -> Date {
        Calendar.current.startOfDay(for: date)
    }

    private func sectionTitle(for date: Date) -> String {
        let calendar = Calendar.current

        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            return date.formatted(date: .abbreviated, time: .omitted)
        }
    }
}
