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

    // Detail fields
    var runtime: Int?
    var budget: Int?
    var revenue: Int?
    var status: String?
    var homepage: String?

    private var genreIdsString: String = ""
    private var spokenLanguagesString: String = ""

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

    @Transient var spokenLanguages: [String] {
        get {
            spokenLanguagesString
                .split(separator: ",")
                .map { String($0) }
                .filter { !$0.isEmpty }
        }
        set {
            spokenLanguagesString = newValue
                .joined(separator: ",")
        }
    }

    init(
        id: Int64 = 0,
        title: String = "",
        posterPath: String? = nil,
        releaseDate: String = "",
        overview: String = "",
        voteAverage: Double = 0,
        lastUpdatedDate: Date = Date(),
        genreIds: [Int] = [],
        runtime: Int? = nil,
        budget: Int? = nil,
        revenue: Int? = nil,
        status: String? = nil,
        homepage: String? = nil,
        spokenLanguages: [String] = []
    ) {
        self.id = id
        self.title = title
        self.posterPath = posterPath
        self.releaseDate = releaseDate
        self.overview = overview
        self.voteAverage = voteAverage
        self.lastUpdatedDate = lastUpdatedDate
        self.genreIds = genreIds
        self.runtime = runtime
        self.budget = budget
        self.revenue = revenue
        self.status = status
        self.homepage = homepage
        self.spokenLanguages = spokenLanguages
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
        self.runtime = movie.runtime
        self.budget = movie.budget
        self.revenue = movie.revenue
        self.status = movie.status
        self.homepage = movie.homepage
        // Map spokenLanguages to their names
        self.spokenLanguages = (movie.spokenLanguages ?? []).map { $0.name }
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
            genres: [],
            genreIds: genreIds, // Uses getter
            runtime: runtime,
            budget: budget,
            revenue: revenue,
            status: status,
            homepage: homepage ?? "",
            spokenLanguages: spokenLanguages.map { Language(name: $0) }
        )
    }
}
