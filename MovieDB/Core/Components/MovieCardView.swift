//
//  MovieCardView.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 11/02/2025.
//

import SwiftUI

struct MovieCardView: View {
    let movie: Movie
    
    var body: some View {
        VStack (spacing: 4){
            movieImage
            infoView
        }
        .background(
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.black.opacity(0.8))
                .stroke(.black)
                .shadow(color: .white, radius: 4, x: 0, y: 2)
        )
    }
    private var movieImage: some View  {
        CachedAsyncImage(
            url: URL(string: "\(Configuration.imageBaseURL)\(movie.posterPath ?? "")")
        ) {
            ZStack {
                Color.black
                ProgressView()
            }
            .frame(height: 220)
            .frame(maxWidth: .infinity)
        } content: { image in
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(height: 220)
                .frame(maxWidth: .infinity)
                .clipped()
        } failure: {
            Image(systemName: "photo.artframe")
                .aspectRatio(contentMode: .fill)
                .frame(height: 220)
                .frame(maxWidth: .infinity)
                .clipped()
        }
    }
    
    private var infoView: some View {
        VStack (alignment: .leading){
            Text(movie.title)
                .font(.headline)
                .fontWeight(.medium)
                .lineLimit(1)
            HStack {
                Text(movie.releaseYear)
                Spacer()
                    .font(.subheadline)
                ratingBadge
            }
        }
        .padding(4)
    }
    
    private var ratingBadge: some View {
        Text("\(movie.voteAverage ?? 0, specifier: "%.1f")★")
            .font(.system(size: 14, weight: .bold))
            .padding(6)
            .background(.ultraThinMaterial)
            .cornerRadius(4)
    }
}

#Preview {
    MovieCardView(movie: Movie.mock)
}
