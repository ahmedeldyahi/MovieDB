//
//  MovieDBApp.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 11/02/2025.
//

import SwiftUI
import SwiftData

@main
struct MovieDBApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .globalErrorToast()
        }
        .modelContainer(for: [CachedMovie.self])
    }
}
