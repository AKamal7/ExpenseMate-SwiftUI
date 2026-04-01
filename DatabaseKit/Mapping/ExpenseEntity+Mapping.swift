//
//  ExpenseEntity+Mapping.swift
//  DatabaseKit
//
//  Created by ahmedkamal on 17/03/2026.
//

import Foundation
import CoreData
import CoreKit

extension ExpenseEntity {
    func toDomain() -> Expense? {
        guard
            let id,
            let date,
            let createdAt,
            let amount,
            let category,
            let categoryId = category.id
        else {
            return nil
        }

        return Expense(
            id: id,
            amount: amount.decimalValue,
            categoryId: categoryId,
            date: date,
            note: note,
            createdAt: createdAt
        )
    }

    func update(from expense: Expense, in context: NSManagedObjectContext) throws {
        self.id = expense.id
        self.amount = NSDecimalNumber(decimal: expense.amount)
        self.date = expense.date
        self.note = expense.note
        self.createdAt = expense.createdAt

        let request: NSFetchRequest<CategoryEntity> = CategoryEntity.fetchRequest()
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %@", expense.categoryId as CVarArg)

        guard let categoryEntity = try context.fetch(request).first else {
            throw AppError.itemNotFound
        }

        self.category = categoryEntity
    }
}
