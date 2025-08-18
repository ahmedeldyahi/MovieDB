//
//  MovieRemoteDataSourceTests.swift
//  MovieDBTests
//
//  Created by Ahmed Eldyahi on 14/02/2025.
//

import XCTest
@testable import MovieDB

final class MovieRemoteDataSourceTests: XCTestCase {
    private var mockNetworkService: MockNetworkService!
    private var sut: MovieRemoteDataSource!

    override func setUp() {
        super.setUp()
        mockNetworkService = MockNetworkService()
        sut = MovieRemoteDataSource(networkService: mockNetworkService)
    }

    override func tearDown() {
        mockNetworkService = nil
        sut = nil
        super.tearDown()
    }

    func testFetchMovies_whenAPISucceeds_shouldReturnMovies() async throws {
        // Given
        
        let jsonData = """
        {
            "page": 1,
            "results": [
                {
                    "id": 1,
                    "title": "Movie A",
                    "subtitle": null,
                    "originalTitle": null,
                    "overview": "Overview A",
                    "voteAverage": 8.0,
                    "posterPath": null,
                    "backdropPath": null,
                    "releaseDate": "2025-01-01",
                    "genres": null,
                    "runtime": null,
                    "budget": null,
                    "revenue": null,
                    "status": null
                }
            ],
            "totalPages": 1,
            "totalResults": 1
        }
        """.data(using: .utf8)!
        
        let expectedMovies = try JSONDecoder().decode(MoviesDBRoot<[Movie]>.self, from: jsonData)
        mockNetworkService.fetchResult = expectedMovies

        // When
        let result = try await sut.discoverMovies(page: 1)

        // Then
        XCTAssertEqual(result.results?.count, 1)
        XCTAssertEqual(result.results?.first?.title, "Movie A")
    }

    func testFetchMovies_whenAPIFails_shouldThrowError() async {
        // Given
        mockNetworkService.fetchError = AppError.offline
        
        // When & Then
        await assertThrowsError(expectedError: .offline) {
            try await sut.discoverMovies(page: 1)
        }
    }
    
    
    func testFetchMovieDetails_whenAPISucceeds_shouldReturnMovieDetail() async throws {
        // Given
        let expectedMovie = Movie(id: 1, title: "Movie A", subtitle: nil, originalTitle: nil, overview: "Overview A", voteAverage: 8.0, posterPath: nil, backdropPath: nil, releaseDate: "2025-01-01", genres: nil, genreIds: [], runtime: nil, budget: nil, revenue: nil, status: nil, homepage: nil, spokenLanguages: [])
        mockNetworkService.fetchResult = expectedMovie

        // When
        let result = try await sut.fetchMovieDetails(movieId: 1)

        // Then
        XCTAssertEqual(result.title, expectedMovie.title)
    }

    func testFetchMovieDetails_whenAPIFails_shouldThrowError() async {
        // Given
        mockNetworkService.fetchError = AppError.offline
        
        // When & Then
        await assertThrowsError(expectedError: .offline) {
            try await sut.fetchMovieDetails(movieId: 1)
        }
    }
}
