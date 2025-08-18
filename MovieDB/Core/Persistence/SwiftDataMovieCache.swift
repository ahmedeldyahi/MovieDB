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


    // MARK: - Fetch Single Movie
    func getMovie(id: Int64, expirationInterval: TimeInterval) async throws -> Movie? {
        let fetchDate = Date().addingTimeInterval(-expirationInterval)
        do {
            let context = try ModelContext(.init(for: CachedMovie.self))
            let fetchDescriptor = FetchDescriptor<CachedMovie>(
                predicate: #Predicate<CachedMovie> { $0.id == id && $0.lastUpdatedDate >= fetchDate }
            )
            let movies = try context.fetch(fetchDescriptor)
            return movies.first?.toDomainModel()
        } catch {
            print("Failed to fetch movie with id \(id): \(error)")
            return nil
        }
    }

    // MARK: - Save Single Movie
    func saveMovie(_ movie: Movie) async throws {
        do {
            let context = try ModelContext(.init(for: CachedMovie.self))
            // Try to fetch existing cached movie by id
            let id: Int64 = Int64(movie.id)
            let fetchDescriptor = FetchDescriptor<CachedMovie>(
                predicate: #Predicate<CachedMovie> { $0.id ==  id }
            )
            let results = try context.fetch(fetchDescriptor)
            if let cachedMovie = results.first {
                cachedMovie.update(with: movie)
            } else {
                let newCachedMovie = CachedMovie()
                newCachedMovie.update(with: movie)
                context.insert(newCachedMovie)
            }
            try context.save()
        } catch {
            print("Failed to save movie with id \(movie.id): \(error)")
        }
    }
}

