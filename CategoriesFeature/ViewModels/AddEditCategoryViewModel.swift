//
//  AddEditCategoryViewModel.swift
//  CategoriesFeature
//
//  Created by ahmedkamal on 19/03/2026.
//

import Foundation
import CoreKit

 final class AddEditCategoryViewModel: ObservableObject {
    @Published var name: String
    @Published var selectedIcon: String
    @Published var selectedColorHex: String
    @Published var errorMessage: String?
    
    private let repository: CategoriesRepository
    private let existingCategory: CoreKit.Category?
    
    var isEditing: Bool {
        existingCategory != nil
    }
    
    var navigationTitle: String {
        isEditing ? "Edit Category" : "Add Category"
    }
    
    var saveButtonTitle: String {
        isEditing ? "Update" : "Save"
    }
    
    init(
        repository: CategoriesRepository,
        category: CoreKit.Category? = nil
    ) {
        self.repository = repository
        self.existingCategory = category
        self.name = category?.name ?? ""
        self.selectedIcon = category?.icon ?? CategoryPresentationOptions.icons.first ?? "folder.fill"
        self.selectedColorHex = category?.colorHex ?? CategoryPresentationOptions.colors.first ?? "#007AFF"
    }
    
    func save() -> Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedName.isEmpty else {
            errorMessage = "Category name is required."
            return false
        }
        
        let category = CoreKit.Category(
            id: existingCategory?.id ?? UUID(),
            name: trimmedName,
            icon: selectedIcon,
            colorHex: selectedColorHex
        )
        
        do {
            if isEditing {
                try repository.updateCategory(category)
            } else {
                try repository.addCategory(category)
            }
            
            errorMessage = nil
            return true
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Something went wrong while saving the category."
            return false
        }
    }
}
