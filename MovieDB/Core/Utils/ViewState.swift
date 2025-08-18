//
//  ViewState.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 12/02/2025.
//

import Foundation
enum ViewState<T: Equatable>: Equatable {
    case loading
    case success(T)
    case error(String)
    
}
