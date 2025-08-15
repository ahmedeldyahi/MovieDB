//
//  MovieRepository.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 12/02/2025.
//

import Foundation

final class MovieRepository: MovieRepositoryProtocol {
    private let remoteDataSource: MovieRemoteDataSourceProtocol
    private let localDataSource: MovieLocalDataSourceProtocol
    
    init(remote: MovieRemoteDataSourceProtocol, local: MovieLocalDataSourceProtocol) {
        self.remoteDataSource = remote
        self.localDataSource = local
    }
    
    
    func fetchGenres() async throws -> [Genre] {
      let genresDTO =   try await remoteDataSource.fetchGenres()
        return genresDTO.genres
        
    }
    
    
    func discoverMovies(page: Int) async throws -> [Movie] {
        if let cachedMovies = try? await localDataSource.getMovies(), !cachedMovies.isEmpty {
            return cachedMovies
        }
        
        do {
            let moviesDTO = try await remoteDataSource.discoverMovies(page: page)
            let movies = moviesDTO.results ?? []
            
            if movies.isEmpty {
                return [] // Avoids breaking the UI
            }
            
            try await localDataSource.saveMovies(movies)
            
            return movies
        } catch {
            throw error
        }
    }
    
    func fetchMovieDetails(movieId: Int) async throws -> Movie {
        try await remoteDataSource.fetchMovieDetails(movieId: movieId)
    }
}

