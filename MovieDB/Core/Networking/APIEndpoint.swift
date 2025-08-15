//
//  APIEndpoint.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 11/02/2025.
//

import Foundation

enum APIEndpoint: APIEndpointContract {
    case genre
    case discoverMovies(page: Int)
    case movieDetail(id: Int)
    
    var path: String {
        return switch self {
        case .genre: "/genre/movie/list"
        case .discoverMovies(page: let page): "/discover/movie"
        case .movieDetail(let id):  "/movie/\(id)"
        }
    }
    
    var queryItems: [URLQueryItem]? {
        return switch self {
        case .discoverMovies(page: let page):
            [
                URLQueryItem(name: "page",value: "\(page)"),
                URLQueryItem(name: "include_adult",value: "false"),
                URLQueryItem(name: "sort_by",value: "popularity.desc"),
            ]
        default: nil
        }
    }
    var urlRequest: URLRequest? {
        var components = URLComponents()
        components.scheme = baseURL.scheme
        components.host = baseURL.host
        components.path = baseURL.path + path
        components.queryItems = queryItems

        
        
        guard let url = components.url else { return nil }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue(
            "Bearer \(Configuration.apiKey)",
            forHTTPHeaderField: "Authorization"
        )
        
        return request
    }
}
