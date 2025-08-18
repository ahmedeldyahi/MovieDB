//
//  MovieDetailViewModelTests.swift
//  MovieDBTests
//
//  Created by Ahmed Eldyahi on 14/02/2025.
//

import XCTest
@testable import MovieDB
import Combine
final class MovieDetailViewModelTests: XCTestCase {
    private var mockUseCase: MockFetchMovieDetailsUseCase!
    private var viewModel: MovieDetailViewModel!
    private var testMovie: Movie!

    @MainActor
    override func setUp() {
        super.setUp()
        mockUseCase = MockFetchMovieDetailsUseCase()
        testMovie = Movie.mock
        viewModel = MovieDetailViewModel(movie: testMovie, fetchDetailsUseCase: mockUseCase)
    }
    
    @MainActor
    override func tearDown() {
        mockUseCase = nil
        viewModel = nil
        testMovie = nil

        super.tearDown()
    }
    
    @MainActor
    func testLoadDetails_whenAPISucceeds_shouldSetSuccessState() async {
        // Given
        let expectedMovie = Movie.mock
        mockUseCase.movieToReturn = expectedMovie

        let expectation = XCTestExpectation(description: "State should change to success")

        let cancellable = viewModel.$state.dropFirst().sink { state in
            if case .success(let movie) = state {
                XCTAssertEqual(movie.title, expectedMovie.title)
                expectation.fulfill()
            }
        }

        // When
        await viewModel.loadDetails()

        // Then
        await fulfillment(of: [expectation], timeout: 1.0)
        cancellable.cancel()
    }

    @MainActor
    func testLoadDetails_whenAPIFails_shouldSetErrorState() async {
        // Given
        mockUseCase.shouldThrowError = true
        mockUseCase.errorToThrow = AppError.decodingFailed
        let expectedErrorMessage = AppError.decodingFailed.errorDescription

        let expectation = XCTestExpectation(description: "State should change to error")

        let cancellable = viewModel.$state.dropFirst().sink { state in
            if case .error(let info) = state {
                XCTAssertEqual(info, expectedErrorMessage)
                expectation.fulfill()
            }
        }

        // When
        await viewModel.loadDetails()

        // Then
        await fulfillment(of: [expectation], timeout: 1.0)
        cancellable.cancel()
    }
    
    @MainActor
    func testLoadDetails_shouldStartWithLoadingState() async {
        // Then
        XCTAssertEqual(viewModel.state, .loading)
        
        // When
        await viewModel.loadDetails()
    }
}
