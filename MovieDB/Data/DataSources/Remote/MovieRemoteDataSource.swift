//
//  MovieRemoteDataSource.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 12/02/2025.
//

import Foundation

final class MovieRemoteDataSource: MovieRemoteDataSourceProtocol {
    private let networkService: NetworkService
    
    init(networkService: NetworkService) {
        self.networkService = networkService
    }
    
    
    func fetchGenres() async throws -> GenreResponse {
        try await networkService.fetch(endpoint: APIEndpoint.genre)
    }
    
    func discoverMovies(page: Int) async throws -> MoviesDBRoot<[Movie]> {
        let endpoint = APIEndpoint.discoverMovies(page: page)
        return try await networkService.fetch(endpoint: endpoint)
    }
    
    func fetchMovieDetails(movieId: Int) async throws -> Movie {
        try await networkService.fetch(endpoint: APIEndpoint.movieDetail(id: movieId))
    }
}
