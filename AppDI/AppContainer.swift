//
//  AppContainer.swift
//  AppDI
//
//  Created by ahmedkamal on 17/03/2026.
//

import Foundation
import CoreKit
import DatabaseKit
import AnalyticsKit
import ReportsFeature
import CategoriesFeature
import AddEditExpenseFeature
import DashboardFeature
import ExpensesFeature

public final class AppContainer {
    public let coreDataStack: CoreDataStack
    public let categoriesRepository: CategoriesRepository
    public let expensesRepository: ExpensesRepository
    public let analyticsService: ExpenseAnalyticsServing

    public init() {
        let stack = CoreDataStack.shared
        self.coreDataStack = stack
        self.categoriesRepository = CoreDataCategoriesRepository(stack: stack)
        self.expensesRepository = CoreDataExpensesRepository(stack: stack)
        self.analyticsService = ExpenseAnalyticsService()
    }
    
    public func makeReportsViewModel() -> ReportsViewModel {
        ReportsViewModel(
            expensesRepository: expensesRepository,
            categoriesRepository: categoriesRepository,
            analyticsService: analyticsService
        )
    }
    
    public func makeCategoriesViewModel() -> CategoriesViewModel {
        CategoriesViewModel(
            repository: categoriesRepository,
            expensesRepository: expensesRepository
        )
    }
    

    public func makeExpensesListViewModel() -> ExpensesListViewModel {
        ExpensesListViewModel(
            expensesRepository: expensesRepository,
            categoriesRepository: categoriesRepository
        )
    }

    public func makeDashboardViewModel() -> DashboardViewModel {
        DashboardViewModel(
            expensesRepository: expensesRepository,
            categoriesRepository: categoriesRepository,
            analyticsService: analyticsService
        )
    }

    public func makeAddExpenseViewModel() -> AddExpenseViewModel {
        AddExpenseViewModel(
            expensesRepository: expensesRepository,
            categoriesRepository: categoriesRepository
        )
    }
}
