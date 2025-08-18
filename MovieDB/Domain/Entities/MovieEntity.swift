//
//  MovieEntity.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 18/08/2025.
//

import Foundation
// MARK: - Protocols

protocol MovieDetailContract {
    var id: Int { get }
    var title: String { get }
    var subtitle: String? { get }
    var overview: String? { get }
    var backdropPath: String? { get }
    var homepage: String? { get }
    var formattedRuntime: String? { get }
    var genreNames: String { get }
    var language: String { get }
    var formattedBudget: String? { get }
    var formattedRevenue: String? { get }
    var releaseYear: String { get }
    var infoItems: [InfoItem] { get }
}
