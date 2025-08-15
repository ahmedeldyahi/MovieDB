//
//  MovieLocalDataSourceProtocol.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 12/02/2025.
//

import Foundation

protocol MovieLocalDataSourceProtocol {
    func getMovies() async throws -> [Movie]?
    func saveMovies(_ movies: [Movie]) async throws
}
