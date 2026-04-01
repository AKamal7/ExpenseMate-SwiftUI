//
//  CoreDataStack.swift
//  DatabaseKit
//
//  Created by ahmedkamal on 17/03/2026.
//

import Foundation
import CoreData
import CoreKit

public final class CoreDataStack {
    public static let shared = CoreDataStack()

    public let persistentContainer: NSPersistentContainer

    public var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }

    private(set) var loadError: AppError?
    var isStoreLoaded: Bool {
        loadError == nil
    }

    public init(inMemory: Bool = false) {
        let bundle = Bundle(for: CoreDataStack.self)

        guard let modelURL = bundle.url(forResource: "ExpenseMate", withExtension: "momd"),
              let model = NSManagedObjectModel(contentsOf: modelURL) else {
            fatalError("Failed to load Core Data model 'ExpenseMate' from DatabaseKit bundle.")
        }

        persistentContainer = NSPersistentContainer(
            name: "ExpenseMate",
            managedObjectModel: model
        )

        if inMemory {
            persistentContainer.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        persistentContainer.loadPersistentStores { [weak self] _, error in
            if let error {
                self?.loadError = .persistentStoreLoadFailed(
                    "Failed to load persistent store: \(error.localizedDescription)"
                )
                return
            }

            self?.persistentContainer.viewContext.automaticallyMergesChangesFromParent = true
            self?.persistentContainer.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        }
    }

    public func saveContext() throws {
        let context = viewContext

        guard isStoreLoaded else {
            throw loadError ?? AppError.storageUnavailable
        }

        guard context.hasChanges else { return }

        do {
            try context.save()
        } catch {
            context.rollback()
            throw AppError.unknown("Failed to save context: \(error.localizedDescription)")
        }
    }
}
