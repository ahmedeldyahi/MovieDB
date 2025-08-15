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
    @Published private(set) var movies: [Movie] = []
    @Published private(set) var filteredMovies: [Movie] = []
    @Published private(set) var genres: [Genre] = []
    @Published private(set) var isLoading = false
    @Published private(set) var isLoadingMore = false
    @Published var error: Error?
    @Published var searchText = ""
    @Published var selectedGenreIDs: Set<Int> = []
    
    // MARK: - Public Properties
    var hasError: Bool { error != nil }
    var hasFilters: Bool { !searchText.isEmpty || !selectedGenreIDs.isEmpty }
    var currentPage = 1
    var totalPages = 1
    
    // MARK: - Private Properties
    private let fetchGenresUseCase: FetchGenresProtocol
    private let fetchMoviesUseCase: FetchMoviesUseCaseProtocol
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init(
        fetchGenresUseCase: FetchGenresProtocol ,
        fetchMoviesUseCase: FetchMoviesUseCaseProtocol
    ) {
        self.fetchGenresUseCase = fetchGenresUseCase
        self.fetchMoviesUseCase = fetchMoviesUseCase
        setupBindings()
        Task {
            await loadInitialData()
        }
    }
    
    // MARK: - Setup
    private func setupBindings() {
        Publishers.CombineLatest3(
            $movies,
            $searchText.debounce(for: .seconds(0.3), scheduler: RunLoop.main),
            $selectedGenreIDs
        )
        .map { (movies, searchText, selectedGenreIDs) in
            movies.filter { movie in
                let matchesSearch = searchText.isEmpty ||
                    movie.title.localizedCaseInsensitiveContains(searchText)
                let genreIds = Set(movie.genreIds ?? [])
                let matchesSelectedGenres = selectedGenreIDs.isEmpty ||
                    !selectedGenreIDs.isDisjoint(with: genreIds)
                return matchesSearch && matchesSelectedGenres
            }
        }
        .assign(to: &$filteredMovies)
    }
    
    // MARK: - Data Loading
    @MainActor
    func loadInitialData() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            genres = try await fetchGenresUseCase.execute()
        } catch {
            self.error = error
            genres = []
        }
        do {
            let moviesPage = try await fetchMoviesUseCase.execute(page: 1)
            movies = moviesPage.results ?? []
            currentPage = moviesPage.page ?? 1
            totalPages = moviesPage.totalPages ?? 1
            if movies.isEmpty { return }
        } catch {
            self.error = error
            movies = []
        }
    }
    
    @MainActor
    func loadNextPage() async {
        guard !isLoadingMore, currentPage < totalPages else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }
        do {
            let nextPage = currentPage + 1
            let moviesPage = try await fetchMoviesUseCase.execute(page: nextPage)
            let newMovies = moviesPage.results ?? []
            if newMovies.isEmpty { return }
            movies.append(contentsOf: newMovies)
            currentPage = moviesPage.page ?? (currentPage + 1)
            totalPages = moviesPage.totalPages ?? totalPages
        } catch {
            self.error = error
        }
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
        guard !isLoadingMore, !movies.isEmpty else { return false }
        return currentItem == movies.last
    }
}
