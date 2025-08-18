//
//  MockFetchGenresUseCase.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 18/08/2025.
//

import Foundation
import XCTest
@testable import MovieDB
// MARK: - Mock for Testing
final class MockFetchGenresUseCase: FetchGenresProtocol {
    var genresToReturn: [Genre] = []
    var shouldThrowError: Bool = false
    var errorToThrow: Error = AppError.offline

    func execute() async throws -> [Genre] {
        if shouldThrowError {
            throw errorToThrow
        }
        return genresToReturn
    }
}
