//
//  MovieRepositoryTests.swift
//  MovieDBTests
//
//  Created by Ahmed Eldyahi on 14/02/2025.
//

import XCTest
@testable import MovieDB

final class MovieRepositoryTests: XCTestCase {
    private var mockRemoteDataSource: MockMovieRemoteDataSource!
    private var mockLocalDataSource: MockMovieLocalDataSource!
    private var sut: MovieRepository!
    
    override func setUp() {
        super.setUp()
        mockRemoteDataSource = MockMovieRemoteDataSource()
        mockLocalDataSource = MockMovieLocalDataSource()
        sut = MovieRepository(remote: mockRemoteDataSource, local: mockLocalDataSource)
    }
    
    override func tearDown() {
        mockRemoteDataSource = nil
        mockLocalDataSource = nil
        sut = nil
        super.tearDown()
    }
    
    func testFetchMovies_whenCacheHasMovies_shouldReturnCachedMovies() async throws {
        // Given
        mockLocalDataSource.storedMovies = [Movie.mock]
        sut = MovieRepository(remote: mockRemoteDataSource, local: mockLocalDataSource,networkMonitor: MockNetworkMonitor(isConnected: false, status: .disconnected))        
        // When
        let result = try await sut.discoverMovies(page: 1)
        
        // Then
        XCTAssertEqual(result.results?.count, 1)
        XCTAssertEqual(result.results?.first?.title, Movie.mock.title)
    }
    
    func testFetchMovies_whenCacheIsEmpty_shouldFetchFromRemoteAndCacheIt() async throws {
        // Given
        let expectedMovies = try JSONDecoder().decode(MoviesDBRoot<[Movie]>.self, from: jsonData)
        
        mockRemoteDataSource.fetchMoviesResult = expectedMovies
        mockLocalDataSource.storedMovies = nil
        
        // When
        let result = try await sut.discoverMovies(page: 1)
        
        // Then
        XCTAssertEqual(result.results?.count, 1)
        XCTAssertEqual(result.results?.first?.title, "Fetched Movie")
        XCTAssertEqual(mockLocalDataSource.storedMovies?.count, 1)
    }
    
    
    func testFetchMovieDetails_whenAPISucceeds_shouldReturnMovie() async throws {
        // Given
        let expectedMovie = Movie(id: 1, title: "Test Movie", subtitle: nil, originalTitle: nil, overview: "Test Overview", voteAverage: 8.5, posterPath: nil, backdropPath: nil, releaseDate: "2025-01-01", genres: nil, genreIds: [], runtime: 120, budget: nil, revenue: nil, status: "Released", homepage: nil, spokenLanguages: nil)
        mockRemoteDataSource.fetchMovieDetailsResult = expectedMovie
        
        // When
        let result = try await sut.fetchMovieDetails(movieId: 1)
        
        // Then
        XCTAssertEqual(result.id, 1)
        XCTAssertEqual(result.title, "Test Movie")
        XCTAssertEqual(result.overview, "Test Overview")
    }
    
    func testFetchMovieDetails_whenAPIFails_shouldThrowError() async {
        // Given
        mockRemoteDataSource.shouldThrowError = true
        mockRemoteDataSource.errorToThrow = AppError.offline
        
        // When & Then
        await assertThrowsError(expectedError: .offline) {
            try await sut.fetchMovieDetails(movieId: 1)
        }
    }
}
