//
//  AppCoordinator.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 14/02/2025.
//

import Foundation
import SwiftUI

@MainActor
final class AppCoordinator: ObservableObject {
    @Published var navigationPath = NavigationPath()
    
    func navigateToDetail(movie: Movie) {
        navigationPath.append(movie)
    }
    
    @ViewBuilder
    func crateDetailView(for movie: Movie) -> some View {
        MovieDetailView(
            viewModel: MovieDetailViewModel(
                movie: movie,
                fetchDetailsUseCase: DependencyContainer.shared.makeFetchMovieDetailsUseCase()
            )
        )
    }
}
