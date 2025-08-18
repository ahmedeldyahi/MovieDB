//
//  MovieDetailSuccessView.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 18/08/2025.
//

import SwiftUI
struct MovieDetailSuccessView: View {
    let movie: Movie 
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                headerImage
                posterAndInfo

                VStack (alignment: .leading, spacing: 16) {
                    overviewSection
                    homepageSection
                    languagesSection
                    
                    if !movie.infoItems.isEmpty {
                        infoSection()
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
    }
    
    // MARK: - Sectioned Helpers

    private var headerImage: some View {
        CachedAsyncImage(
            url: URL(string: "\(Configuration.imageBaseURL)\(movie.backdropPath ?? "")")
        ) {
            ProgressView()
                .frame(maxWidth: .infinity)
        } content: { image in
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(maxWidth: .infinity)
                .clipped()
        } failure: {
            Image(systemName: "film.fill")
                .aspectRatio(contentMode: .fill)
                .frame(maxWidth: .infinity)
                .clipped()
        }
        .frame(height: 220)
        .clipped()
    }

    private var posterAndInfo: some View {
        HStack(alignment: .top, spacing: 16) {
            CachedAsyncImage(
                url: URL(string: "\(Configuration.imageBaseURL)\(movie.posterPath ?? "")")
            ) {
                ProgressView()
                    .frame(width: 120, height: 180)
            } content: { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 120, height: 180)
                    .clipped()
                    .cornerRadius(8)
            } failure: {
                Image(systemName: "photo")
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 120, height: 180)
                    .foregroundColor(.gray)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text("\(movie.title) (\(movie.releaseYear ))")
                    .titleStyle()
                    .fixedSize(horizontal: false, vertical: true)
                
                if movie.genres != nil {
                    Text(movie.genreNames)
                        .subtitleStyle()
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer()
        }
        .padding(.horizontal)
    }

    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Overview")
                .headlineStyle()
            Text(movie.overview ?? "")
                .bodyStyle()
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var homepageSection: some View {
        Group {
            if let homepage = movie.homepage, let url = URL(string: homepage) {
                HStack {
                    Text("Homepage:")
                        .bodyStyle()
                        .bold()
                    Link(homepage, destination: url)
                        .foregroundColor(.blue)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
            }
        }
    }
    private var languagesSection: some View {
        InfoItemView(label: "Languages", value: movie.language )
        
    }

    private func infoSection() -> some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(Array(stride(from: 0, to: movie.infoItems.count, by: 2)), id: \.self) { idx in
                    let item = movie.infoItems[idx]
                    InfoItemView(label: item.label, value: item.value )
                }
            }
            Spacer()
            VStack(alignment: .leading, spacing: 16) {
                ForEach(Array(stride(from: 1, to: movie.infoItems.count, by: 2)), id: \.self) { idx in
                    let item = movie.infoItems[idx]
                    InfoItemView(label: item.label, value: item.value)
                }
            }
        }
    }
}
