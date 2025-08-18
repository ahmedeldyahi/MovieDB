//
//  CoreDataMovieCacheTests.swift
//  MovieDBTests
//
//  Created by Ahmed Eldyahi on 14/02/2025.
//

import XCTest
import CoreData
@testable import MovieDB

final class CoreDataMovieCacheTests: XCTestCase {
    private var sut: SwiftDataMovieCache!

    override func setUp() {
        super.setUp()
        sut = SwiftDataMovieCache.createForTesting()
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    func test_saveAndGetMovies_shouldReturnCorrectData() async throws {
        // Given
        let movies = [Movie.mock]

        // When
        try await sut.saveMovies(movies)
        let fetchedMovies = try await sut.getMovies(expirationInterval: 60)

        // Then
        XCTAssertNotNil(fetchedMovies)
        XCTAssertEqual(fetchedMovies?.count, 1)
        XCTAssertEqual(fetchedMovies?.first?.id, movies.first?.id)
    }

    func test_saveMovies_shouldReplaceOldData() async throws {
        // Given
        let oldMovies = [
            Movie(
                id: 4,
                title: "Old Movie 1",
                subtitle: nil,
                originalTitle: nil,
                overview: "Old Overview",
                voteAverage: 5.5,
                posterPath: nil,
                backdropPath: nil,
                releaseDate: "2024-11-01",
                genres: [],
                genreIds: [],
                runtime: nil,
                budget: nil,
                revenue: nil,
                status: nil,
                homepage: "",
                spokenLanguages: []
            )
        ]
        let newMovies = [
            Movie(
                id: 5,
                title: "New Movie",
                subtitle: nil,
                originalTitle: nil,
                overview: "New Overview",
                voteAverage: 9.0,
                posterPath: nil,
                backdropPath: nil,
                releaseDate: "2025-03-01",
                genres: [],
                genreIds: [],
                runtime: nil,
                budget: nil,
                revenue: nil,
                status: nil,
                homepage: "",
                spokenLanguages: []
            )
        ]

        // When
        try await sut.saveMovies(oldMovies)
        try await sut.saveMovies(newMovies)
        let fetchedMovies = try await sut.getMovies(expirationInterval: 60)

        // Then
        XCTAssertEqual(fetchedMovies?.count, 1)
        XCTAssertEqual(fetchedMovies?.first?.title, "New Movie")
    }

    func test_saveAndGetSingleMovie_shouldReturnCorrectData() async throws {
        // Given
        let movie = Movie.mock

        // When
        try await sut.saveMovie(movie)
        let fetchedMovie = try await sut.getMovie(id: Int64(movie.id), expirationInterval: 60)

        // Then
        XCTAssertNotNil(fetchedMovie)
        XCTAssertEqual(fetchedMovie?.id, movie.id)
        XCTAssertEqual(fetchedMovie?.title, movie.title)
    }

    func test_getMovie_whenMovieDoesNotExist_shouldReturnNil() async throws {
        // When
        let fetchedMovie = try await sut.getMovie(id: 9999, expirationInterval: 60)

        // Then
        XCTAssertNil(fetchedMovie)
    }
}

extension SwiftDataMovieCache {
    static func createForTesting() -> SwiftDataMovieCache {
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType

        return SwiftDataMovieCache()
    }
}

extension Movie {
    static let mock = Movie(
        id: 1,
        title: "The Great Adventure",
        subtitle: "An Epic Journey",
        originalTitle: "The Great Adventure Original",
        overview: "A thrilling tale of courage and discovery as a group of friends embark on an unforgettable adventure across uncharted lands.",
        voteAverage: 8.5,
        posterPath: "/ombsmhYUqR4qqOLOxAyr5V8hbyv.jpg",
        backdropPath: "/backdropPathMock.jpg",
        releaseDate: "2023-11-15",
        genres: [],
        genreIds: [12, 14, 28],
        runtime: 142,
        budget: 150000000,
        revenue: 450000000,
        status: "Released",
        homepage: "",
        spokenLanguages: []
    )
}
