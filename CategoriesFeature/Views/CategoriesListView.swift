//
//  CategoriesListView.swift
//  CategoriesFeature
//
//  Created by ahmedkamal on 19/03/2026.
//

import SwiftUI
import CoreKit

public struct CategoriesListView: View {
    @StateObject private var viewModel: CategoriesViewModel
    @State private var isPresentingAddCategory = false
    @State private var selectedCategory: CoreKit.Category?

    public init(viewModel: CategoriesViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    public var body: some View {
        NavigationStack {
            Group {
                if viewModel.categories.isEmpty {
                    ContentUnavailableView(
                        "No Categories Yet",
                        systemImage: "folder",
                        description: Text("Start by adding your first category.")
                    )
                } else {
                    List {
                        ForEach(viewModel.categories) { category in
                            Button {
                                selectedCategory = category
                            } label: {
                                HStack(spacing: 12) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color(hex: category.colorHex).opacity(0.15))
                                            .frame(width: 40, height: 40)

                                        Image(systemName: category.icon)
                                            .foregroundStyle(Color(hex: category.colorHex))
                                    }

                                    Text(category.name)
                                        .font(.headline)

                                    Spacer()
                                }
                            }
                            .buttonStyle(.plain)
                        }
                        .onDelete(perform: viewModel.deleteCategory)
                    }
                    .scrollContentBackground(.hidden)
                    .contentMargins(.bottom, 90, for: .scrollContent)
                }
            }
            .navigationTitle("Categories")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingAddCategory = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isPresentingAddCategory) {
                AddEditCategoryView(
                    viewModel: viewModel.makeAddEditCategoryViewModel()
                )
            }
            .sheet(item: $selectedCategory) { category in
                AddEditCategoryView(
                    viewModel: viewModel.makeAddEditCategoryViewModel(category: category)
                )
            }
            .alert(
                "Unable to Delete Category",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }
}
