//
//  MovieDetailView.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 14/02/2025.
//

import SwiftUI

struct MovieDetailView: View {
    @StateObject var viewModel: MovieDetailViewModel
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            content
        }
        .navigationTitle(viewModel.movie.title)
        .task {
            viewModel.loadDetails()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
        case .success (let movie):
            MovieDetailSuccessView(movie: movie)
        case .error(let errorInfo):
            ErrorView(title: errorInfo) {
                viewModel.loadDetails()
            }
        }
    }
}
