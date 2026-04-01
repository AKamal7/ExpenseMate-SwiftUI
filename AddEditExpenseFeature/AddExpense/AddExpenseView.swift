//
//  AddExpenseView.swift
//  AddEditExpenseFeature
//
//  Created by ahmedkamal on 19/03/2026.
//

import SwiftUI
import CoreKit

public struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: AddExpenseViewModel

    public init(viewModel: AddExpenseViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section("Expense Info") {
                    TextField("Amount", text: $viewModel.amountText)
                        .keyboardType(.decimalPad)
                        .onChange(of: viewModel.amountText) { _, newValue in
                            viewModel.amountText = NumericInputHelper.sanitizeDecimalInput(newValue)
                        }
                    Picker("Category", selection: Binding(
                        get: { viewModel.selectedCategoryId },
                        set: { viewModel.selectedCategoryId = $0 }
                    )) {
                        ForEach(viewModel.categories) { category in
                            Text(category.name)
                                .tag(Optional(category.id))
                        }
                    }

                    DatePicker("Date", selection: $viewModel.date, displayedComponents: .date)

                    TextField("Note", text: $viewModel.note, axis: .vertical)
                        .lineLimit(3...5)
                }

                if let errorMessage = viewModel.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }
                }
            }
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(viewModel.isSaving)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .disabled(viewModel.isSaving)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        if viewModel.save() {
                            dismiss()
                        }
                    }
                    .disabled(viewModel.isSaving)
                }
            }
        }
    }
}
