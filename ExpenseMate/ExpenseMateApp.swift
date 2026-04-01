//
//  ExpenseMateApp.swift
//  ExpenseMate
//
//  Created by ahmedkamal on 17/03/2026.
//

import SwiftUI

@main
struct ExpenseMateApp: App {
    private let container = AppContainer()

    var body: some Scene {
        WindowGroup {
            AppRootView(container: container)
        }
    }
}
