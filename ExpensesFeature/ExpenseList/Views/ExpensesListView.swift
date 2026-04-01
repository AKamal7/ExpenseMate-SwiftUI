//
//  ExpensesListView.swift
//  ExpensesFeature
//
//  Created by ahmedkamal on 19/03/2026.
//

import SwiftUI
import CoreKit
import DesignSystem

public struct ExpensesListView: View {
    @StateObject private var viewModel: ExpensesListViewModel
    @State private var showFilterSheet = false

    public init(viewModel: ExpensesListViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    public var body: some View {
        NavigationStack {
            Group {
                if viewModel.sections.isEmpty {
                    ContentUnavailableView(
                        "No Expenses Yet",
                        systemImage: "tray",
                        description: Text("Add your first expense using the + button.")
                    )
                } else {
                    List {
                        ForEach(viewModel.sections) { section in
                            Section(section.title) {
                                ForEach(section.items) { expense in
                                    NavigationLink {
                                        ExpenseDetailsView(
                                            viewModel: viewModel.makeExpenseDetailsViewModel(for: expense)
                                        )
                                    } label: {
                                        HStack(spacing: 12) {
                                            ZStack {
                                                RoundedRectangle(cornerRadius: 10)
                                                    .fill(Color(hex: viewModel.categoryColorHex(for: expense)).opacity(0.15))
                                                    .frame(width: 40, height: 40)

                                                Image(systemName: viewModel.categoryIcon(for: expense))
                                                    .foregroundStyle(Color(hex: viewModel.categoryColorHex(for: expense)))
                                            }

                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(viewModel.categoryName(for: expense))
                                                    .font(.headline)

                                                if let note = expense.note, !note.isEmpty {
                                                    Text(note)
                                                        .font(.caption)
                                                        .foregroundStyle(.secondary)
                                                        .lineLimit(1)
                                                }

                                                Text(expense.date.formatted(date: .abbreviated, time: .omitted))
                                                    .font(.caption2)
                                                    .foregroundStyle(.secondary)
                                            }

                                            Spacer()

                                            Text(CurrencyFormatting.dollars(expense.amount))
                                                .font(.headline)
                                        }
                                    }
                                }
                                .onDelete { offsets in
                                    viewModel.deleteExpense(at: offsets, in: section)
                                }
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .contentMargins(.bottom, 80, for: .scrollContent)
                }
            }
            .navigationTitle("Expenses")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showFilterSheet = true
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .sheet(isPresented: $showFilterSheet) {
                ExpensesFilterSheetView(
                    viewModel: ExpensesFilterViewModel(
                        filter: viewModel.filter,
                        categories: Array(viewModel.categoriesById.values).sorted { $0.name < $1.name }
                    ),
                    onApply: { filter in
                        viewModel.applyFilter(filter)
                    }
                )
            }
        }
    }
}
