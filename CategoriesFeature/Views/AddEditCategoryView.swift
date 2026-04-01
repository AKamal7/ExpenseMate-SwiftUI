//
//  AddEditCategoryView.swift
//  CategoriesFeature
//
//  Created by ahmedkamal on 19/03/2026.
//

import SwiftUI

struct AddEditCategoryView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: AddEditCategoryViewModel

    private let columns = [
        GridItem(.adaptive(minimum: 50))
    ]

    init(viewModel: AddEditCategoryViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 12) {
                        Image(systemName: viewModel.selectedIcon)
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(Color(hex: viewModel.selectedColorHex))
                            .frame(width: 72, height: 72)
                            .background(Color(hex: viewModel.selectedColorHex).opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 16))

                        TextField("Category name", text: $viewModel.name)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Choose Icon")
                            .font(.headline)
                            .padding(.horizontal)

                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(CategoryPresentationOptions.icons, id: \.self) { icon in
                                Button {
                                    viewModel.selectedIcon = icon
                                } label: {
                                    Image(systemName: icon)
                                        .font(.system(size: 20))
                                        .frame(width: 50, height: 50)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(viewModel.selectedIcon == icon ? Color.gray.opacity(0.2) : Color.clear)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(viewModel.selectedIcon == icon ? Color.primary : Color.secondary.opacity(0.3), lineWidth: 1)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Choose Color")
                            .font(.headline)
                            .padding(.horizontal)

                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(CategoryPresentationOptions.colors, id: \.self) { hex in
                                Button {
                                    viewModel.selectedColorHex = hex
                                } label: {
                                    Circle()
                                        .fill(Color(hex: hex))
                                        .frame(width: 36, height: 36)
                                        .overlay(
                                            Circle()
                                                .stroke(viewModel.selectedColorHex == hex ? Color.primary : Color.clear, lineWidth: 3)
                                        )
                                        .padding(6)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }

                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .font(.footnote)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle(viewModel.navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button(viewModel.saveButtonTitle) {
                        if viewModel.save() {
                            dismiss()
                        }
                    }
                }
            }
        }
    }
}
