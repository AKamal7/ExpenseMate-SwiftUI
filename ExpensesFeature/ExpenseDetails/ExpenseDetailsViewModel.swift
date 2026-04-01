//
//  ExpenseDetailsViewModel.swift
//  ExpensesFeature
//
//  Created by ahmedkamal on 23/03/2026.
//

import Foundation
import Combine
import CoreKit
import AddEditExpenseFeature

public final class ExpenseDetailsViewModel: ObservableObject {
    @Published private(set) var expense: Expense
    @Published private(set) var category: CoreKit.Category?
    @Published var errorMessage: String?
    
    private let categoriesRepository: CategoriesRepository
    private let expensesRepository: ExpensesRepository
    private var cancellables = Set<AnyCancellable>()

    public init(
        expense: Expense,
        expensesRepository: ExpensesRepository,
        categoriesRepository: CategoriesRepository
    ) {
        self.expense = expense
        self.expensesRepository = expensesRepository
        self.categoriesRepository = categoriesRepository

        categoriesRepository.categoriesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] categories in
                guard let self else { return }
                self.category = categories.first(where: { $0.id == expense.categoryId })
            }
            .store(in: &cancellables)

        expensesRepository.expensesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] expenses in
                guard let self else { return }
                if let updatedExpense = expenses.first(where: { $0.id == expense.id }) {
                    self.expense = updatedExpense
                }
            }
            .store(in: &cancellables)
    }

    func deleteExpense() {
        do {
            try expensesRepository.deleteExpense(id: expense.id)
            errorMessage = nil
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Failed to delete expense."
        }
    }
    
    func makeEditExpenseViewModel() -> EditExpenseViewModel {
        EditExpenseViewModel(
            expense: expense,
            expensesRepository: expensesRepository,
            categoriesRepository: categoriesRepository
        )
    }
}
