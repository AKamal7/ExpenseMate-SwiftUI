//
//  AppRootView.swift
//  ExpenseMate
//
//  Created by ahmedkamal on 19/03/2026.
//

import SwiftUI
import AppDI
import CategoriesFeature
import ExpensesFeature
import DashboardFeature
import ReportsFeature
import AddEditExpenseFeature

enum AppTab {
    case categories
    case expenses
    case dashboard
    case reports
}

struct AppRootView: View {
    private let container: AppContainer
    
    @State private var selectedTab: AppTab = .categories
    @State private var showAddExpenseSheet = false
    
    init(container: AppContainer) {
        self.container = container
    }
    
    var body: some View {
        Group {
            switch selectedTab {
            case .categories:
                CategoriesListView(
                    viewModel: container.makeCategoriesViewModel()
                )
            case .expenses:
                ExpensesListView(viewModel: container.makeExpensesListViewModel())
                
            case .dashboard:
                DashboardView(viewModel: container.makeDashboardViewModel())
                
            case .reports:
                ReportsView(viewModel: container.makeReportsViewModel())
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                Color.clear.frame(height: 42)
                
                CustomTabBar(
                    selectedTab: $selectedTab,
                    onAddTapped: {
                        showAddExpenseSheet = true
                    }
                )
            }
        }
        .sheet(isPresented: $showAddExpenseSheet) {
            AddExpenseView(viewModel: container.makeAddExpenseViewModel())
        }
    }
}
