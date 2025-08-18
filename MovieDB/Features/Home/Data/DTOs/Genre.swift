//
//  Genre.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 18/08/2025.
//

struct Genre: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
}

struct GenreResponse: Decodable {
    let genres: [Genre]
}

struct Language: Decodable, Hashable {
    let name: String
}
