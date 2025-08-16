//
//  HomeViewModel.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 16/08/2025.
//

import Combine
import Foundation

final class HomeViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var state: ViewState<[Movie]> = .loading
    @Published private(set) var genres: [Genre] = []
    @Published var searchText = ""
    @Published var selectedGenreIDs: Set<Int> = []
    @Published private(set) var isLoadingMore = false

    
    // MARK: - Public Properties
    var hasFilters: Bool { !searchText.isEmpty || !selectedGenreIDs.isEmpty }
    var currentPage = 1
    var totalPages = 1
    
    // MARK: - Private Properties
    private let fetchGenresUseCase: FetchGenresProtocol
    private let fetchMoviesUseCase: FetchMoviesUseCaseProtocol
    
    // MARK: - Initialization
    init(
        fetchGenresUseCase: FetchGenresProtocol ,
        fetchMoviesUseCase: FetchMoviesUseCaseProtocol
    ) {
        self.fetchGenresUseCase = fetchGenresUseCase
        self.fetchMoviesUseCase = fetchMoviesUseCase
        Task {
            await loadInitialData()
        }
    }
    
    var filteredMovies: [Movie] {
        guard case let .success(movies) = state else { return [] }
        return movies.filter { movie in
            let matchesSearch = searchText.isEmpty ||
                movie.title.localizedCaseInsensitiveContains(searchText)
            let genreIds = Set(movie.genreIds ?? [])
            let matchesSelectedGenres = selectedGenreIDs.isEmpty ||
                !selectedGenreIDs.isDisjoint(with: genreIds)
            return matchesSearch && matchesSelectedGenres
        }
    }
    
    // MARK: - Data Loading
    @MainActor
    func loadInitialData() async {
        state = .loading
        do {
            genres = try await fetchGenresUseCase.execute()
        } catch {
            genres = []
            state = .error((error as? AppError)?.errorDescription ?? error.localizedDescription )
            return
        }
        do {
            let moviesPage = try await fetchMoviesUseCase.execute(page: 1)
            let movies = moviesPage.results ?? []
            updatePagination(from: moviesPage)
            if movies.isEmpty {
                state = .success([])
                return
            }
            state = .success(movies)
        } catch {
            state = .error((error as? AppError)?.errorDescription ?? error.localizedDescription )
        }
    }
    
    @MainActor
    func loadNextPage() async {
        guard case var .success(movies) = state,
              currentPage < totalPages,
              !isLoadingMore else { return }
        
        isLoadingMore = true
        defer { isLoadingMore = false }
        
        do {
            let nextPage = currentPage + 1
            let moviesPage = try await fetchMoviesUseCase.execute(page: nextPage)
            let newMovies = moviesPage.results ?? []
            if !newMovies.isEmpty {
                movies.append(contentsOf: newMovies)
                updatePagination(from: moviesPage)
                state = .success(movies)
            }
        } catch {
            state = .error((error as? AppError)?.errorDescription ?? error.localizedDescription )
        }
    }
    
    private func updatePagination(from moviesPage: MoviesDBRoot<[Movie]>) {
        currentPage = moviesPage.page ?? currentPage
        totalPages = moviesPage.totalPages ?? totalPages
    }
    
    // MARK: - User Actions
    func toggleGenreSelection(_ genreID: Int) {
        if selectedGenreIDs.contains(genreID) {
            selectedGenreIDs.remove(genreID)
        } else {
            selectedGenreIDs.insert(genreID)
        }
    }
    
    func clearFilters() {
        searchText = ""
        selectedGenreIDs = []
    }
    
    func shouldLoadMoreData(currentItem: Movie) -> Bool {
        guard case let .success(movies) = state, !movies.isEmpty else { return false }
        return currentItem == movies.last
    }
}
