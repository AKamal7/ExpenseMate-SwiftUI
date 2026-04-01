//
//  CoreDataCategoriesRepository.swift
//  DatabaseKit
//
//  Created by ahmedkamal on 17/03/2026.
//

import Foundation
import CoreData
import Combine
import CoreKit

public final class CoreDataCategoriesRepository: CategoriesRepository {
    private let stack: CoreDataStack
    private let subject = CurrentValueSubject<[CoreKit.Category], Never>([])

    public var categoriesPublisher: AnyPublisher<[CoreKit.Category], Never> {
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

    public func addCategory(_ category: CoreKit.Category) throws {
         guard stack.isStoreLoaded else {
             throw stack.loadError ?? AppError.storageUnavailable
         }

         let context = stack.viewContext
         let entity = CategoryEntity(context: context)
         entity.update(from: category)

         do {
             try stack.saveContext()
             try refresh()
         } catch {
             context.rollback()
             throw mapSaveError(error, fallback: AppError.saveFailed)
         }
     }

    public func updateCategory(_ category: CoreKit.Category) throws {
        guard stack.isStoreLoaded else {
            throw stack.loadError ?? AppError.storageUnavailable
        }
        
        let context = stack.viewContext
        let request: NSFetchRequest<CategoryEntity> = CategoryEntity.fetchRequest()
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %@", category.id as CVarArg)

        do {
            guard let entity = try context.fetch(request).first else {
                throw AppError.itemNotFound
            }

            entity.update(from: category)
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

    public func deleteCategory(id: UUID) throws {
         guard stack.isStoreLoaded else {
             throw stack.loadError ?? AppError.storageUnavailable
         }
         
        let context = stack.viewContext
        let request: NSFetchRequest<CategoryEntity> = CategoryEntity.fetchRequest()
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
         
        let request: NSFetchRequest<CategoryEntity> = CategoryEntity.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(key: "name", ascending: true)
        ]

        do {
            let entities = try stack.viewContext.fetch(request)
            let categories = entities.compactMap { $0.toDomain() }
            subject.send(categories)
        } catch {
            subject.send([])
            throw AppError.fetchFailed
        }
    }

    public func mapSaveError(_ error: Error, fallback: AppError) -> AppError {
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
