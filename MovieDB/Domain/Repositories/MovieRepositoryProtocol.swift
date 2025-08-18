//
//  MovieRepositoryProtocol.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 12/02/2025.
//

import Foundation

protocol MovieRepositoryProtocol {
    func fetchGenres() async throws -> [Genre]
    func discoverMovies(page: Int) async throws -> MoviesDBRoot<[Movie]>
    func fetchMovieDetails(movieId: Int) async throws -> Movie
}
