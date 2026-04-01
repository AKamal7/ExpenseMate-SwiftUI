//
//  CategoryEntity+Mapping.swift
//  DatabaseKit
//
//  Created by ahmedkamal on 17/03/2026.
//

import Foundation
import CoreData
import CoreKit

 extension CategoryEntity {
    func toDomain() -> CoreKit.Category? {
        guard
            let id,
            let name,
            let icon,
            let colorHex
        else {
            return nil
        }

        return Category(
            id: id,
            name: name,
            icon: icon,
            colorHex: colorHex
        )
    }

    func update(from category: CoreKit.Category) {
        self.id = category.id
        self.name = category.name
        self.icon = category.icon
        self.colorHex = category.colorHex
    }
}
