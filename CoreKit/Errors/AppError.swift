//
//  AppError.swift
//  CoreKit
//
//  Created by ahmedkamal on 17/03/2026.
//

import Foundation

public enum AppError: LocalizedError, Equatable {
    case saveFailed
    case fetchFailed
    case updateFailed
    case deleteFailed
    case itemNotFound
    case invalidData
    case storageUnavailable
    case persistentStoreLoadFailed(String)
    case unknown(String)

    public var errorDescription: String? {
        switch self {
        case .saveFailed:
            return "Failed to save your changes."
        case .fetchFailed:
            return "Failed to load data."
        case .updateFailed:
            return "Failed to update the item."
        case .deleteFailed:
            return "Failed to delete the item."
        case .itemNotFound:
            return "The requested item was not found."
        case .invalidData:
            return "The data is invalid."
        case .storageUnavailable:
            return "Storage is currently unavailable."
        case .persistentStoreLoadFailed(let message):
            return message
        case .unknown(let message):
            return message
        }
    }
}
