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
    private let networkMonitor: NetworkMonitorContract
    
    
    init(remote: MovieRemoteDataSourceProtocol,
         local: MovieLocalDataSourceProtocol,
         networkMonitor: NetworkMonitorContract = NetworkMonitor.shared
    ) {
        self.remoteDataSource = remote
        self.localDataSource = local
        self.networkMonitor = networkMonitor
    }
    
    
    func fetchGenres() async throws -> [Genre] {
        let genresDTO =   try await remoteDataSource.fetchGenres()
        return genresDTO.genres
        
    }
    
    
    func discoverMovies(page: Int) async throws -> MoviesDBRoot<[Movie]> {
        if networkMonitor.isConnected {
            let moviesDTO = try await remoteDataSource.discoverMovies(page: page)
            let movies = moviesDTO.results ?? []
            if !movies.isEmpty {
                try await localDataSource.saveMovies(movies)
            }
            return MoviesDBRoot<[Movie]>(
                page: moviesDTO.page,
                results: movies,
                totalPages: moviesDTO.totalPages,
                totalResults: moviesDTO.totalResults
            )
        } else {
            let cachedMovies = try? await localDataSource.getMovies()
            if let movies = cachedMovies, !movies.isEmpty {
                return MoviesDBRoot<[Movie]>(
                    page: 1,
                    results: movies,
                    totalPages: 1,
                    totalResults: movies.count
                )
            } else {
                throw AppError.emptyData
            }
        }
    }
    
    func fetchMovieDetails(movieId: Int) async throws -> Movie {
        if networkMonitor.isConnected {
            let movie = try await remoteDataSource.fetchMovieDetails(movieId: movieId)
            try await localDataSource.saveMovie(movie)
            return movie
        } else {
            if let cachedMovie = try? await localDataSource.getMovie(id: movieId) {
                return cachedMovie
            } else {
                throw AppError.emptyData
            }
        }
    }
}
