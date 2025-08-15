//
//  CachedMovie.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 15/08/2025.
//


import Foundation
import SwiftData

@Model
final class CachedMovie {
    var id: Int64
    var title: String
    var posterPath: String?
    var releaseDate: String
    var overview: String
    var voteAverage: Double
    var lastUpdatedDate: Date
    
    private var genreIdsString: String = ""
    
    @Transient var genreIds: [Int] {
        get {
            genreIdsString
                .split(separator: ",")
                .compactMap { Int($0) }
        }
        set {
            genreIdsString = newValue
                .map(String.init)
                .joined(separator: ",")
        }
    }
    
    init(id: Int64 = 0,
         title: String = "",
         posterPath: String? = nil,
         releaseDate: String = "",
         overview: String = "",
         voteAverage: Double = 0,
         lastUpdatedDate: Date = Date(),
         genreIds: [Int] = []) {
        self.id = id
        self.title = title
        self.posterPath = posterPath
        self.releaseDate = releaseDate
        self.overview = overview
        self.voteAverage = voteAverage
        self.lastUpdatedDate = lastUpdatedDate
        self.genreIds = genreIds
    }

    func update(with movie: Movie) {
        self.id = Int64(movie.id)
        self.title = movie.title
        self.posterPath = movie.posterPath
        self.releaseDate = movie.releaseDate
        self.overview = movie.overview ?? ""
        self.voteAverage = movie.voteAverage ?? 0
        self.lastUpdatedDate = Date()
        self.genreIds = movie.genreIds ?? [] // Uses setter
    }

    func toDomainModel() -> Movie? {
        guard !title.isEmpty,
              !releaseDate.isEmpty,
              !overview.isEmpty else {
            return nil
        }

        return Movie(
            id: Int(id),
            title: title,
            subtitle: posterPath,  // Verify if this mapping is correct
            originalTitle: releaseDate,  // Verify if this mapping is correct
            overview: overview,
            voteAverage: voteAverage,
            posterPath: posterPath,
            backdropPath: nil,
            releaseDate: releaseDate,
            genreIds: genreIds, // Uses getter
            runtime: nil,
            budget: nil,
            revenue: nil,
            status: nil
        )
    }
}
