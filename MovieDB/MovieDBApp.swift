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
            HomeView(
                viewModel: HomeViewModel(
                    fetchGenresUseCase: DependencyContainer.shared.makeFetchGenresUseCase(),
                    fetchMoviesUseCase: DependencyContainer.shared.makeFetchMoviesUseCase()
                )
            )
                .preferredColorScheme(.dark)
                .globalErrorToast()
        }
        .modelContainer(for: [CachedMovie.self])
    }
}
