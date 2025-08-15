//
//  FetchMoviesUseCase.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 12/02/2025.
//

import Foundation

struct FetchMoviesUseCase: FetchMoviesUseCaseProtocol {
    private let repository: MovieRepositoryProtocol
    private let category: MovieCategory
    
    init(repository: MovieRepositoryProtocol, category: MovieCategory) {
        self.repository = repository
        self.category = category
    }
    
    func execute(page: Int) async throws -> [Movie] {
        return try await repository.discoverMovies(page: page)
    }
}
