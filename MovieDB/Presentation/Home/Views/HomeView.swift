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
    
    var body: some View {
        NavigationStack(path: $coordinator.navigationPath) {
            VStack(spacing: 8) {
                genresView
                content
            }
            .searchable(text: $viewModel.searchText, prompt: "Search movies...")
            .navigationTitle("Watch New Movies")
            .navigationDestination(for: Movie.self) { movie in
                coordinator.crateDetailView(for: movie)
            }
        }
    }
    
    @ViewBuilder private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .success(let movies):
            success(movies)
        case .error(let errorInfo):
            ErrorView(title: errorInfo) {
                Task {
                    await viewModel.loadInitialData()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private func success(_ movies: [Movie]) -> some View {
        let filteredMovies = viewModel.filteredMovies
        if filteredMovies.isEmpty {
            return ErrorView(title: "No movies found",
                      buttonAction: "Clear Filters",
                      action: viewModel.hasFilters ? viewModel.clearFilters : nil)
//            return AnyView(
//                VStack(spacing: 16) {
//                    Image(systemName: "film")
//                        .font(.system(size: 48))
//                        .foregroundColor(.secondary)
//                    
//                    Text("No movies found")
//                        .font(.title2)
//                    
//                    if viewModel.hasFilters {
//                        Button("Clear Filters") {
//                            viewModel.clearFilters()
//                        }
//                        .buttonStyle(.borderedProminent)
//                    }
//                }
//                .padding()
//                .frame(maxWidth: .infinity, maxHeight: .infinity)
//            )
        } else {
            return AnyView(
                ScrollView {
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible()), count: 2),
                        spacing: 16)
                    {
                        ForEach(filteredMovies) { movie in
                            VStack(alignment: .leading, spacing: 4) {
                                MovieCardView(movie: movie)
                                    .onTapGesture {
                                        coordinator.navigateToDetail(movie: movie)
                                    }
                                    .onAppear {
                                        if viewModel.shouldLoadMoreData(currentItem: movie) {
                                            Task {
                                                await viewModel.loadNextPage()
                                            }
                                        }
                                    }
                            }
                            .cornerRadius(8)
                        }
                        
                        if viewModel.isLoadingMore {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                    .padding(.horizontal)
                }
            )
        }
    }
    
    private var genresView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(viewModel.genres) { genre in
                    GenreChip(
                        genre: genre,
                        isSelected: viewModel.selectedGenreIDs.contains(genre.id),
                        onSelect: { viewModel.toggleGenreSelection(genre.id) }
                    )
                }
            }
            .padding(.horizontal)
        }
    }
}
