//
//  EditExpenseViewModel.swift
//  AddEditExpenseFeature
//
//  Created by ahmedkamal on 23/03/2026.
//

import Foundation
import Combine
import CoreKit
 
public final class EditExpenseViewModel: ObservableObject {
    @Published var amountText: String
    @Published var selectedCategoryId: UUID?
    @Published var date: Date
    @Published var note: String
    @Published var errorMessage: String?

    @Published private(set) var categories: [CoreKit.Category] = []

    private let originalExpense: Expense
    private let expensesRepository: ExpensesRepository
    private let categoriesRepository: CategoriesRepository
    private var cancellables = Set<AnyCancellable>()

    public init(
        expense: Expense,
        expensesRepository: ExpensesRepository,
        categoriesRepository: CategoriesRepository
    ) {
        self.originalExpense = expense
        self.expensesRepository = expensesRepository
        self.categoriesRepository = categoriesRepository

        self.amountText = expense.amount.description
        self.selectedCategoryId = expense.categoryId
        self.date = expense.date
        self.note = expense.note ?? ""

        categoriesRepository.categoriesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] categories in
                self?.categories = categories
                if self?.selectedCategoryId == nil {
                    self?.selectedCategoryId = categories.first?.id
                }
            }
            .store(in: &cancellables)
    }

    public func save() -> Bool {
        let cleanedAmount = amountText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard let amount = Decimal(string: cleanedAmount), amount > 0 else {
            errorMessage = "Enter a valid amount greater than 0."
            return false
        }

        guard let selectedCategoryId else {
            errorMessage = "Please select a category."
            return false
        }

        let updatedExpense = Expense(
            id: originalExpense.id,
            amount: amount,
            categoryId: selectedCategoryId,
            date: date,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : note,
            createdAt: originalExpense.createdAt
        )

        do {
            try expensesRepository.updateExpense(updatedExpense)
            errorMessage = nil
            return true
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Something went wrong while updating the expense."
            return false
        }
    }
}
