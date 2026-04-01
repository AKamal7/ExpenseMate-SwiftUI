//
//  CoreDataExpensesRepository.swift
//  DatabaseKit
//
//  Created by ahmedkamal on 17/03/2026.
//

import Foundation
import CoreData
import Combine
import CoreKit

public final class CoreDataExpensesRepository: ExpensesRepository {
    private let stack: CoreDataStack
    private let subject = CurrentValueSubject<[Expense], Never>([])

    public var expensesPublisher: AnyPublisher<[Expense], Never> {
        subject.eraseToAnyPublisher()
    }

    public init(stack: CoreDataStack = .shared) {
        self.stack = stack

        do {
            try refresh()
        } catch {
            subject.send([])
        }
    }

    public func addExpense(_ expense: Expense) throws {
        guard stack.isStoreLoaded else {
              throw stack.loadError ?? AppError.storageUnavailable
          }
         
        let context = stack.viewContext
        let entity = ExpenseEntity(context: context)
         try entity.update(from: expense, in: context)
        do {
            try stack.saveContext()
            try refresh()
        } catch {
            context.rollback()
            throw mapSaveError(error, fallback: .saveFailed)
        }
    }

    public func updateExpense(_ expense: Expense) throws {
         guard stack.isStoreLoaded else {
               throw stack.loadError ?? AppError.storageUnavailable
           }
         
        let context = stack.viewContext
        let request: NSFetchRequest<ExpenseEntity> = ExpenseEntity.fetchRequest()
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %@", expense.id as CVarArg)

        do {
            guard let entity = try context.fetch(request).first else {
                throw AppError.itemNotFound
            }

            try entity.update(from: expense, in: context)
            try stack.saveContext()
            try refresh()
        } catch let error as AppError {
            context.rollback()
            throw error
        } catch {
            context.rollback()
            throw mapSaveError(error, fallback: .updateFailed)
        }
    }

    public func deleteExpense(id: UUID) throws {
         guard stack.isStoreLoaded else {
               throw stack.loadError ?? AppError.storageUnavailable
           }
         
        let context = stack.viewContext
        let request: NSFetchRequest<ExpenseEntity> = ExpenseEntity.fetchRequest()
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)

        do {
            guard let entity = try context.fetch(request).first else {
                throw AppError.itemNotFound
            }

            context.delete(entity)
            try stack.saveContext()
            try refresh()
        } catch let error as AppError {
            context.rollback()
            throw error
        } catch {
            context.rollback()
            throw mapSaveError(error, fallback: .deleteFailed)
        }
    }

    public func refresh() throws {
         guard stack.isStoreLoaded else {
                subject.send([])
                throw stack.loadError ?? AppError.storageUnavailable
            }
         
        let request: NSFetchRequest<ExpenseEntity> = ExpenseEntity.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(key: "date", ascending: false)
        ]

        do {
            let entities = try stack.viewContext.fetch(request)
            let expenses = entities.compactMap { $0.toDomain() }
            subject.send(expenses)
        } catch {
            subject.send([])
            throw AppError.fetchFailed
        }
    }

    private func mapSaveError(_ error: Error, fallback: AppError) -> AppError {
        if let appError = error as? AppError {
            return appError
        }

        if let cocoaError = error as? CocoaError {
            return .unknown(cocoaError.localizedDescription)
        }

        if let nsError = error as NSError? {
            return .unknown(nsError.localizedDescription)
        }

        return fallback
    }
}
