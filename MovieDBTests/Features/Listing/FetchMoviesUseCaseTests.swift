//
//  FetchMoviesUseCaseTests.swift
//  MovieDBTests
//
//  Created by Ahmed Eldyahi on 14/02/2025.
//

import XCTest
@testable import MovieDB

final class FetchMoviesUseCaseTests: XCTestCase {
    private var mockRepository: MockMovieRepository!
    private var useCase: FetchMoviesUseCase!

    override func setUp() {
        super.setUp()
        mockRepository = MockMovieRepository()
        useCase = FetchMoviesUseCase(repository: mockRepository)
    }

    override func tearDown() {
        mockRepository = nil
        useCase = nil
        super.tearDown()
    }

    func testExecute_whenRepositorySucceeds_shouldReturnMovies() async throws {
        // Given
        let expectedTitle = "The Great Adventure"

        let expectedMovies = [Movie.mock]
        mockRepository.fetchMoviesResult = expectedMovies

        // When
        let fetched = try await useCase.execute(page: 1)

        // Then
        XCTAssertEqual(fetched.results?.count, 1)
        XCTAssertEqual(fetched.results?.first?.title, expectedTitle)
    }

    func testExecute_whenRepositoryFails_shouldThrowError() async {
        // Given
        mockRepository.shouldThrowError = true

        // When & Then
        
        await assertThrowsError(expectedError: .offline) {
            try await useCase.execute(page: 1)
        }

    }
}
