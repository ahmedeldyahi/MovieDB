//
//  MovieCacheProtocol.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 12/02/2025.
//

import Foundation

protocol MovieCacheProtocol {
    func getMovies(expirationInterval: TimeInterval) async throws -> [Movie]?
    func saveMovies(_ movies: [Movie]) async throws
}
