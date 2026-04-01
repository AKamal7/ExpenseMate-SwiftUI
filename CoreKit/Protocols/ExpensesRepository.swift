//
//  ExpensesRepository.swift
//  CoreKit
//
//  Created by ahmedkamal on 17/03/2026.
//

import Foundation
import Combine

public protocol ExpensesRepository {
    var expensesPublisher: AnyPublisher<[Expense], Never> { get }

    func addExpense(_ expense: Expense) throws
    func updateExpense(_ expense: Expense) throws
    func deleteExpense(id: UUID) throws
    func refresh() throws
}
