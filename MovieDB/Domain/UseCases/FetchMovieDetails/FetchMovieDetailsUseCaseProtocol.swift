//
//  FetchMovieDetailsUseCaseProtocol.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 18/08/2025.
//


protocol FetchMovieDetailsUseCaseProtocol {
    func execute(movieId: Int) async throws -> Movie
}