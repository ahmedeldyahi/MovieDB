//
//  FetchGenresProtocol.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 15/08/2025.
//


protocol FetchGenresProtocol {
    func execute() async throws -> [Genre]
}
