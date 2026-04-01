//
//  CategoriesViewModel.swift
//  CategoriesFeature
//
//  Created by ahmedkamal on 19/03/2026.
//

import Foundation
import Combine
import CoreKit

public final class CategoriesViewModel: ObservableObject {
    @Published public private(set) var categories: [CoreKit.Category] = []
    @Published public var errorMessage: String?

    private let repository: CategoriesRepository
    private let expensesRepository: ExpensesRepository
    private var expenses: [Expense] = []
    private var cancellables = Set<AnyCancellable>()

    public init(
        repository: CategoriesRepository,
        expensesRepository: ExpensesRepository
    ) {
        self.repository = repository
        self.expensesRepository = expensesRepository

        repository.categoriesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] categories in
                self?.categories = categories
            }
            .store(in: &cancellables)

        expensesRepository.expensesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] expenses in
                self?.expenses = expenses
            }
            .store(in: &cancellables)
    }

    public func deleteCategory(at offsets: IndexSet) {
        for index in offsets {
            let category = categories[index]

            let isUsed = expenses.contains { $0.categoryId == category.id }
            guard !isUsed else {
                errorMessage = "This category can't be deleted because it is used by existing expenses."
                continue
            }

            do {
                try repository.deleteCategory(id: category.id)
                errorMessage = nil
            } catch {
                errorMessage = (error as? LocalizedError)?.errorDescription ?? "Failed to delete category."
            }
        }
    }
    
     func makeAddEditCategoryViewModel(category: CoreKit.Category? = nil) -> AddEditCategoryViewModel {
        AddEditCategoryViewModel(
            repository: repository,
            category: category
        )
    }
}
