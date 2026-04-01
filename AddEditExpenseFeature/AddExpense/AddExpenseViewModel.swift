//
//  AddExpenseViewModel.swift
//  AddEditExpenseFeature
//
//  Created by ahmedkamal on 19/03/2026.
//

import Foundation
import Combine
import CoreKit

public final class AddExpenseViewModel: ObservableObject {
    @Published var amountText: String = ""
    @Published var selectedCategoryId: UUID?
    @Published var date: Date = Date()
    @Published var note: String = ""
    @Published var errorMessage: String?
    @Published private(set) var isSaving = false

    @Published private(set) var categories: [CoreKit.Category] = []

    private let expensesRepository: ExpensesRepository
    private let categoriesRepository: CategoriesRepository
    private var cancellables = Set<AnyCancellable>()

    public init(
        expensesRepository: ExpensesRepository,
        categoriesRepository: CategoriesRepository
    ) {
        self.expensesRepository = expensesRepository
        self.categoriesRepository = categoriesRepository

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

    func save() -> Bool {
        guard !isSaving else { return false }

        let cleanedAmount = amountText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard let amount = Decimal(string: cleanedAmount), amount > 0 else {
            errorMessage = "Enter a valid amount greater than 0."
            return false
        }

        guard let selectedCategoryId else {
            errorMessage = "Please select a category."
            return false
        }

        isSaving = true
        defer { isSaving = false }

        let expense = Expense(
            id: UUID(),
            amount: amount,
            categoryId: selectedCategoryId,
            date: date,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : note,
            createdAt: Date()
        )

        do {
            try expensesRepository.addExpense(expense)
            errorMessage = nil
            return true
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Something went wrong while saving the expense."
            return false
        }
    }
    
    func resetForm() {
        amountText = ""
        selectedCategoryId = categories.first?.id
        date = Date()
        note = ""
        errorMessage = nil
        isSaving = false
    }
}
