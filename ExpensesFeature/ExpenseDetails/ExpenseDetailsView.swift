//
//  ExpenseDetailsView.swift
//  ExpensesFeature
//
//  Created by ahmedkamal on 23/03/2026.
//

import SwiftUI
import CoreKit
import AddEditExpenseFeature
import DesignSystem

 struct ExpenseDetailsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: ExpenseDetailsViewModel
    @State private var showDeleteConfirmation = false
    @State private var showEditSheet = false

    init(viewModel: ExpenseDetailsViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        List {
            Section("Amount") {
                Text(CurrencyFormatting.dollars(viewModel.expense.amount))
                    .font(.title2.bold())
            }

            Section("Category") {
                HStack(spacing: 12) {
                    if let category = viewModel.category {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(hex: category.colorHex).opacity(0.15))
                                .frame(width: 40, height: 40)

                            Image(systemName: category.icon)
                                .foregroundStyle(Color(hex: category.colorHex))
                        }

                        Text(category.name)
                    } else {
                        Text("Uncategorized")
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Date") {
                Text(viewModel.expense.date.formatted(date: .complete, time: .omitted))
            }

            Section("Note") {
                if let note = viewModel.expense.note, !note.isEmpty {
                    Text(note)
                } else {
                    Text("No note")
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                Button("Edit Expense") {
                    showEditSheet = true
                }

                Button("Delete Expense", role: .destructive) {
                    showDeleteConfirmation = true
                }
            }
        }
        .navigationTitle("Expense Details")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "Are you sure you want to delete this expense?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                viewModel.deleteExpense()
                dismiss()
            }

            Button("Cancel", role: .cancel) { }
        }
        .sheet(isPresented: $showEditSheet) {
            EditExpenseView(
                viewModel: viewModel.makeEditExpenseViewModel()
            )
        }
    }
}
