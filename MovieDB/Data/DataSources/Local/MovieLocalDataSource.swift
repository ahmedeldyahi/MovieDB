//
//  MovieLocalDataSource.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 12/02/2025.
//

import Foundation

final class MovieLocalDataSource: MovieLocalDataSourceProtocol {
    private let cache: MovieCacheProtocol
    private let expirationInterval: TimeInterval = 3600 // 1 hour
    
    init(cache: MovieCacheProtocol) {
        self.cache = cache
    }
    
    func getMovies() async throws -> [Movie]? {
        try await cache.getMovies(expirationInterval: expirationInterval)
    }
    
    func saveMovies(_ movies: [Movie]) async throws {
        try await cache.saveMovies(movies)
    }
    
    func getMovie(id: Int) async throws -> Movie? {
        try await cache.getMovie(id: Int64(id), expirationInterval: expirationInterval)
    }
    
    func saveMovie(_ movie: Movie) async throws {
        try await cache.saveMovie(movie)
    }
}
