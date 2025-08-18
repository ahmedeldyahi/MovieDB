//
//  HomeViewModelTests.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 18/08/2025.
//

import XCTest
@testable import MovieDB

final class HomeViewModelTests: XCTestCase {
    var sut: HomeViewModel!
    var mockFetchGenresUseCase: MockFetchGenresUseCase!
    var mockFetchMoviesUseCase: MockFetchMoviesUseCase!

    override func setUp() {
        super.setUp()
        mockFetchGenresUseCase = MockFetchGenresUseCase()
        mockFetchMoviesUseCase = MockFetchMoviesUseCase()
        sut = HomeViewModel(
            fetchGenresUseCase: mockFetchGenresUseCase,
            fetchMoviesUseCase: mockFetchMoviesUseCase
        )
    }

    override func tearDown() {
        sut = nil
        mockFetchGenresUseCase = nil
        mockFetchMoviesUseCase = nil
        super.tearDown()
    }

    // MARK: - Tests

    func testLoadInitialData_whenAPISucceeds_shouldSetSuccessState() async {
        // Given
        let expectedGenres = [Genre(id: 1, name: "Action"), Genre(id: 2, name: "Drama")]
        mockFetchGenresUseCase.genresToReturn = expectedGenres

        let expectedMovies = [
            Movie.mock,
            Movie(id: 2, title: "Another Movie", subtitle: nil, originalTitle: nil,
                  overview: "Test", voteAverage: 7.0,
                  posterPath: nil, backdropPath: nil, releaseDate: "2025-01-01",
                  genres: [], genreIds: [1], runtime: nil, budget: nil, revenue: nil,
                  status: nil, homepage: "", spokenLanguages: [])
        ]
        mockFetchMoviesUseCase.moviesToReturn = MoviesDBRoot(page: 1, results: expectedMovies, totalPages: 1, totalResults: expectedMovies.count)

        // When
        await sut.loadInitialData()

        // Then
        XCTAssertEqual(sut.genres, expectedGenres)
        if case .success(let movies) = sut.state {
            XCTAssertEqual(movies.count, expectedMovies.count)
        } else {
            XCTFail("Expected success state")
        }
    }

    func testLoadInitialData_whenMoviesEmpty_shouldReturnEmptyState() async {
        // Given
        mockFetchGenresUseCase.genresToReturn = []
        mockFetchMoviesUseCase.moviesToReturn = MoviesDBRoot(page: 1, results: [], totalPages: 1, totalResults: 0)

        // When
        await sut.loadInitialData()

        // Then
        if case .success(let movies) = sut.state {
            XCTAssertTrue(movies.isEmpty)
        } else {
            XCTFail("Expected empty success state")
        }
    }

    func testLoadInitialData_whenMoviesFails_shouldSetErrorState() async {
        // Given
        mockFetchGenresUseCase.shouldThrowError = true
        mockFetchMoviesUseCase.shouldThrowError = true

        // When
        await sut.loadInitialData()

        // Then
        if case .error = sut.state {
            XCTAssertTrue(true)
        } else {
            XCTFail("Expected error state")
        }
    }

    func testLoadNextPage_whenHasMorePages_shouldAppendMovies() async {
        // Given
        let page1Movies = [Movie.mock]
        mockFetchMoviesUseCase.moviesToReturn = MoviesDBRoot(page: 1, results: page1Movies, totalPages: 2, totalResults: 2)
        await sut.loadInitialData()

        // Page 2
        let page2Movies = [
            Movie(id: 3, title: "Page 2 Movie", subtitle: nil, originalTitle: nil,
                  overview: "Page 2", voteAverage: 6.0,
                  posterPath: nil, backdropPath: nil, releaseDate: "2025-02-01",
                  genres: [], genreIds: [2], runtime: nil, budget: nil, revenue: nil,
                  status: nil, homepage: "", spokenLanguages: [])
        ]
        mockFetchMoviesUseCase.moviesToReturn = MoviesDBRoot(page: 2, results: page2Movies, totalPages: 2, totalResults: 2)
        sut.totalPages = 2
        sut.currentPage = 1

        // When
        await sut.loadNextPage()

        // Then
        if case .success(let movies) = sut.state {
            XCTAssertEqual(movies.count, 2)
            XCTAssertEqual(movies.last?.title, "Page 2 Movie")
        } else {
            XCTFail("Expected success state with appended movies")
        }
    }

    func testToggleGenreSelection_shouldAddAndRemoveGenre() {
        // When
        sut.toggleGenreSelection(1)
        XCTAssertTrue(sut.selectedGenreIDs.contains(1))

        sut.toggleGenreSelection(1)
        XCTAssertFalse(sut.selectedGenreIDs.contains(1))
    }

    func testClearFilters_shouldResetSearchTextAndGenres() {
        // Given
        sut.searchText = "Test"
        sut.selectedGenreIDs = [1, 2]

        // When
        sut.clearFilters()

        // Then
        XCTAssertTrue(sut.searchText.isEmpty)
        XCTAssertTrue(sut.selectedGenreIDs.isEmpty)
    }

    func testFilteredMovies_shouldFilterBySearchAndGenre() {
        // Given
        let movies = [
            Movie(id: 1, title: "Action Movie", subtitle: nil, originalTitle: nil,
                  overview: "", voteAverage: 7.0, posterPath: nil, backdropPath: nil,
                  releaseDate: "", genres: [], genreIds: [1], runtime: nil, budget: nil,
                  revenue: nil, status: nil, homepage: "", spokenLanguages: []),
            Movie(id: 2, title: "Drama Movie", subtitle: nil, originalTitle: nil,
                  overview: "", voteAverage: 7.0, posterPath: nil, backdropPath: nil,
                  releaseDate: "", genres: [], genreIds: [2], runtime: nil, budget: nil,
                  revenue: nil, status: nil, homepage: "", spokenLanguages: [])
        ]
        sut.state = .success(movies)

        // When
        sut.searchText = "Action"

        // Then
        XCTAssertEqual(sut.filteredMovies.count, 1, "Should filter movies by title")

        // When filtering by genre
        sut.searchText = ""
        sut.selectedGenreIDs = [2]

        // Then
        XCTAssertEqual(sut.filteredMovies.count, 1, "Should filter movies by genre")
    }
}
