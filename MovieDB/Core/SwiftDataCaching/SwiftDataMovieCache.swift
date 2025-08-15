//
//  SwiftDataMovieCache.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 13/02/2025.
//

import Foundation
import SwiftData

final class SwiftDataMovieCache: MovieCacheProtocol {
    // MARK: - Singleton
    static let shared = SwiftDataMovieCache()

    // MARK: - Fetch Movies (Array)
    func getMovies(expirationInterval: TimeInterval) async throws -> [Movie]? {
        let fetchDate = Date().addingTimeInterval(-expirationInterval)
        do {
            let context = try ModelContext(.init(for: CachedMovie.self))
            let fetchDescriptor = FetchDescriptor<CachedMovie>(
                predicate: #Predicate<CachedMovie> { $0.lastUpdatedDate >= fetchDate }
            )
            let movies = try context.fetch(fetchDescriptor)
            let domainMovies = movies.compactMap { $0.toDomainModel() }
            return domainMovies
        } catch {
            print("Failed to fetch movies: \(error)")
            return []
        }
    }

    // MARK: - Save Movies (Array)
    func saveMovies(_ movies: [Movie]) async throws {
        do {
            let context = try ModelContext(.init(for: CachedMovie.self))
            try context.delete(model: CachedMovie.self)
            for movie in movies {
                let cachedMovie = CachedMovie()
                cachedMovie.update(with: movie)
                context.insert(cachedMovie)
            }
            try context.save()
        } catch {
            print("Failed to save movies: \(error)")
        }
    }

    // MARK: - Delete Movies by Category
    private func deleteMovies() async throws {
        do {
            let context = try ModelContext(.init(for: CachedMovie.self))
            try context.delete(model: CachedMovie.self)
            try context.save()
        } catch {
            print("Failed to delete movies: \(error)")
        }
    }
}

// MARK: - Error Handling
enum CacheError: Error {
    case unexpectedError
    case invalidData
    case storageFull
}
