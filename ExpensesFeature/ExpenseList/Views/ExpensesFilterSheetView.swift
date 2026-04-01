//
//  ExpensesFilterSheetView.swift
//  ExpensesFeature
//
//  Created by ahmedkamal on 23/03/2026.
//

import SwiftUI
import CoreKit
import AddEditExpenseFeature

struct ExpensesFilterSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: ExpensesFilterViewModel

    let onApply: (ExpenseFilter) -> Void

    init(
        viewModel: ExpensesFilterViewModel,
        onApply: @escaping (ExpenseFilter) -> Void
    ) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.onApply = onApply
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Category") {
                    Picker("Category", selection: $viewModel.selectedCategoryId) {
                        Text("All Categories").tag(Optional<UUID>.none)

                        ForEach(viewModel.categories) { category in
                            Text(category.name)
                                .tag(Optional(category.id))
                        }
                    }
                }

                Section("Date Range") {
                    DatePicker(
                        "Start Date",
                        selection: Binding(
                            get: { viewModel.startDate ?? Date() },
                            set: { viewModel.startDate = $0 }
                        ),
                        displayedComponents: .date
                    )

                    Toggle(
                        "Enable Start Date",
                        isOn: Binding(
                            get: { viewModel.startDate != nil },
                            set: { isOn in
                                viewModel.startDate = isOn ? (viewModel.startDate ?? Date()) : nil
                            }
                        )
                    )

                    DatePicker(
                        "End Date",
                        selection: Binding(
                            get: { viewModel.endDate ?? Date() },
                            set: { viewModel.endDate = $0 }
                        ),
                        displayedComponents: .date
                    )

                    Toggle(
                        "Enable End Date",
                        isOn: Binding(
                            get: { viewModel.endDate != nil },
                            set: { isOn in
                                viewModel.endDate = isOn ? (viewModel.endDate ?? Date()) : nil
                            }
                        )
                    )
                }

                Section("Amount Range") {
                    TextField("Minimum Amount", text: $viewModel.minAmountText)
                        .keyboardType(.decimalPad)
                        .onChange(of: viewModel.minAmountText) { _, newValue in
                            viewModel.minAmountText = NumericInputHelper.sanitizeDecimalInput(newValue)
                        }

                    TextField("Maximum Amount", text: $viewModel.maxAmountText)
                        .keyboardType(.decimalPad)
                        .onChange(of: viewModel.maxAmountText) { _, newValue in
                            viewModel.maxAmountText = NumericInputHelper.sanitizeDecimalInput(newValue)
                        }
                }

                Section("Sort By") {
                    Picker("Sort", selection: $viewModel.sortOption) {
                        ForEach(ExpenseSortOption.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                }
            }
            .navigationTitle("Filter Expenses")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Reset") {
                        viewModel.reset()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Apply") {
                        onApply(viewModel.buildFilter())
                        dismiss()
                    }
                }
            }
        }
    }
}
