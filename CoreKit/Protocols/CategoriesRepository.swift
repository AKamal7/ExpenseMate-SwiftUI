//
//  CategoriesRepository.swift
//  CoreKit
//
//  Created by ahmedkamal on 17/03/2026.
//

import Foundation
import Combine

public protocol CategoriesRepository {
    var categoriesPublisher: AnyPublisher<[Category], Never> { get }

    func addCategory(_ category: Category) throws
    func updateCategory(_ category: Category) throws
    func deleteCategory(id: UUID) throws
    func refresh() throws
}
