//
//  Movie.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 12/02/2025.
//

import Foundation
import SwiftUI
struct Movie: Decodable, Identifiable, Hashable {
    let id: Int
    let title: String
    let subtitle: String?
    let originalTitle: String?
    let overview: String?
    let voteAverage: Double?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String
    let genres: [Genre]?
    let genreIds: [Int]?
    let runtime: Int?
    let budget: Int?
    let revenue: Int?
    let status: String?
    let homepage: String?
    let spokenLanguages: [Language]?
}

extension Movie {
    static let mock = Movie(
        id: 1,
        title: "The Great Adventure",
        subtitle: "An Epic Journey",
        originalTitle: "The Great Adventure Original",
        overview: "A thrilling tale of courage and discovery as a group of friends embark on an unforgettable adventure across uncharted lands.",
        voteAverage: 8.5,
        posterPath: "/ombsmhYUqR4qqOLOxAyr5V8hbyv.jpg",
        backdropPath: "/backdropPathMock.jpg",
        releaseDate: "2023-11-15",
        genres: [],
        genreIds: [12, 14, 28],
        runtime: 142,
        budget: 150000000,
        revenue: 450000000,
        status: "Released",
        homepage: "",
        spokenLanguages: []
    )
}

extension Movie: MovieDetailContract {
    var formattedRuntime: String? {
        guard let runtime = runtime else { return nil }
        let hours = runtime / 60
        let minutes = runtime % 60
        return "\(hours)h \(minutes)m"
    }
    
    var genreNames: String {
        return (genres?.map{$0.name} ?? []).joined(separator: ", ")
    }
    var language: String {
        return (spokenLanguages?.map{$0.name} ?? []).joined(separator: ", ")
    }
    
    var formattedBudget: String? {
        budget.map {
            NumberFormatter.currencyFormatter.string(from: NSNumber(value: $0))?.replacingOccurrences(of: "US", with: "")
        } ?? nil
    }
    
    var formattedRevenue: String? {
        revenue.map {
            NumberFormatter.currencyFormatter.string(from: NSNumber(value: $0))?.replacingOccurrences(of: "US", with: "")
        } ?? nil
    }
    
    var releaseYear: String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "yyyy"
        outputFormatter.locale = Locale(identifier: "en_US_POSIX")
        if let date = inputFormatter.date(from: releaseDate) {
            return outputFormatter.string(from: date)
        } else {
            return releaseDate // or "" if you prefer empty string on failure
        }
    }
    
    var languageInfoItem: InfoItem? {
        let lang = language.trimmingCharacters(in: .whitespacesAndNewlines)
        // Return nil if language is empty
        return lang.isEmpty ? nil : InfoItem(label: "Language", value: lang, isLink: false)
    }
    
    var homepageInfoItem: InfoItem? {
        // Return nil if homepage is nil or empty
        guard let homepage = homepage, !homepage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        return InfoItem(label: "Homepage", value: homepage, isLink: true)
    }
    
    var infoItems: [InfoItem] {
        let items: [InfoItem?] = [
            InfoItem(label: "Status", value: status),
            InfoItem(label: "Runtime", value: formattedRuntime),
            InfoItem(label: "Budget", value: formattedBudget),
            InfoItem(label: "Revenue", value: formattedRevenue),
        ]
        return items.compactMap { $0 }
    }
}
