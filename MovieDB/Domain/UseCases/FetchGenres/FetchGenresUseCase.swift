//
//  FetchGenresUseCase.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 15/08/2025.
//

struct FetchGenresUseCase: FetchGenresProtocol {
    private let repository: MovieRepositoryProtocol
    
    init(repository: MovieRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute() async throws -> [Genre] {
        return try await repository.fetchGenres()
    }
}
