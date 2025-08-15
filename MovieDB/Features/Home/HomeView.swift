//
//  HomeView.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 15/08/2025.
//


import SwiftUI

struct HomeView: View {
    @StateObject var viewModel: HomeViewModel
    @StateObject var coordinator: AppCoordinator = AppCoordinator()

    @State private var searchText = ""
    
    var body: some View {
        NavigationStack(path: $coordinator.navigationPath) {
            contentView
                .searchable(text: $searchText, prompt: "Search movies...")
                .onChange(of: searchText) { viewModel.searchText = $0 }
                .navigationTitle("Trending Movies")
                .navigationDestination(for: Movie.self) { movie in
                    MovieDetailView(
                        viewModel: MovieDetailViewModel(
                            movie: movie,
                            fetchDetailsUseCase: DependencyContainer.shared.makeFetchMovieDetailsUseCase()
                        )
                    )
                }
//                .alert("Error", isPresented: $viewModel.hasError, presenting: viewModel.error) { _ in
//                    Button("OK") {}
//                } message: { error in
//                    Text(error.localizedDescription)
//                }
        }
        
    }
    
    @ViewBuilder
    private var contentView: some View {
        VStack(spacing: 8) {
            genresView
            moviesListView
        }
    }
    
    private var genresView: some View {
//        ScrollView(.horizontal, showsIndicators: false) {
//            HStack(spacing: 12) {
//                ForEach(viewModel.genres) { genre in
//                    GenreChip(
//                        genre: genre,
//                        isSelected: viewModel.selectedGenreIDs.contains(genre.id),
//                        onSelect: { viewModel.toggleGenreSelection(genre.id) }
//                    )
//                }
//            }
//            .padding(.horizontal)
//        }
//        .padding(.vertical, 8)
//        .background(Color.secondary.opacity(0.05))
        
        // Genres Scroll
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(viewModel.genres) { genre in
                                Button(action: {
                                    viewModel.toggleGenreSelection(genre.id)
                                }) {
                                    Text(genre.name)
                                        .padding(.vertical, 4)
                                        .padding(.horizontal, 16)
                                        .background(viewModel.selectedGenreIDs.contains(genre.id) ? Color.yellow : Color.clear)
                                        .foregroundColor(viewModel.selectedGenreIDs.contains(genre.id) ? Color.black : Color.white)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 20)
                                                .stroke(Color.yellow, lineWidth: 1)
                                        )
                                        .cornerRadius(20)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
    }
    
    private var moviesListView: some View {
        Group {
            if viewModel.isLoading && viewModel.movies.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if viewModel.filteredMovies.isEmpty {
                emptyStateView
            } else {
                List {
                    moviesSection
                    paginationLoader
                }
                .listStyle(.plain)
            }
        }
    }
    
    private var moviesSection: some View {
//        Section {
//            ForEach(viewModel.filteredMovies) { movie in
//                NavigationLink {
////                    MovieDetailView(viewModel: MovieDetailViewModel(movieID: movie.id))
//                } label: {
//                    MovieCardView(movie: movie)
//                }
//                .onAppear {
//                    if viewModel.shouldLoadMoreData(currentItem: movie) {
//                        Task {
//                            await viewModel.loadNextPage()
//                        }
//                    }
//                }
//            }
//        }
        
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(viewModel.filteredMovies) { movie in
                    VStack(alignment: .leading, spacing: 4) {
                        
                        MovieCardView(movie: movie)
                            .onTapGesture {
                                coordinator.navigateToDetail(movie: movie)
                            }
                        
                    }
                    .background(Color.black)
                    .cornerRadius(8)
                }
            }
//            .padding()
        }
    }
    
    private var paginationLoader: some View {
        Section {
            if viewModel.isLoadingMore {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
                .listRowSeparator(.hidden)
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "film")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text("No movies found")
                .font(.title2)
            
            if viewModel.hasFilters {
                Button("Clear Filters") {
                    viewModel.clearFilters()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}



import SwiftUI


// GenreChip.swift
struct GenreChip: View {
    let genre: Genre
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            Text(genre.name)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    isSelected ? Color.blue : Color.secondary.opacity(0.2)
                )
                .foregroundColor(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}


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
    private let movieRepository: MovieRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init(movieRepository: MovieRepositoryProtocol = DependencyContainer.shared.movieRepository) {
        self.movieRepository = movieRepository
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
        .map { [weak self] (movies, searchText, genreIDs) in
            movies.filter { movie in
                let matchesSearch = searchText.isEmpty ||
                    movie.title.localizedCaseInsensitiveContains(searchText)
                let matchesGenre = genreIDs.isEmpty ||
                !genreIDs.intersection(movie.genreIds ?? []).isEmpty
                return matchesSearch && matchesGenre
            }
        }
        .assign(to: &$filteredMovies)
    }
    
    // MARK: - Data Loading
    @MainActor
    func loadInitialData() async {
        guard !isLoading else { return }
        
        
        let genres = try? await movieRepository.fetchGenres()
        self.genres = genres ?? []
        isLoading = false
        
        let movies = try? await movieRepository.discoverMovies(page: currentPage + 1)
        self.movies = movies ?? []
        
        isLoading = true
        currentPage += 1
//            .flatMap { [weak self] genres -> AnyPublisher<MoviesPage, Error> in
//                self?.genres = genres
//                return self?.movieRepository.fetchTrendingMovies(page: 1) ?? Empty().eraseToAnyPublisher()
//            }
//            .sink { [weak self] completion in
//                self?.isLoading = false
//                if case .failure(let error) = completion {
//                    self?.error = error
//                }
//            } receiveValue: { [weak self] page in
//                self?.handleNewPage(page)
//            }
//            .store(in: &cancellables)
    }
    
    func loadNextPage() async {
        guard !isLoadingMore, currentPage < totalPages else { return }
        isLoadingMore = true
        
        let movies = try? await movieRepository.discoverMovies(page: currentPage + 1)
        self.movies = movies ?? []
//            .sink { [weak self] completion in
//                self?.isLoadingMore = false
//                if case .failure(let error) = completion {
//                    self?.error = error
//                }
//            } receiveValue: { [weak self] page in
//                self?.handleNewPage(page)
//            }
//            .store(in: &cancellables)
    }
    
//    private func handleNewPage(_ page: MoviesPage) {
//        currentPage = page.page
//        totalPages = page.totalPages
//        movies.append(contentsOf: page.movies)
//    }
    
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

