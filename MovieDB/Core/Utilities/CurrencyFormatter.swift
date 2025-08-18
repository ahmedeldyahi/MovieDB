//
//  File.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 18/08/2025.
//

import Foundation
// MARK: - NumberFormatter extension
extension NumberFormatter {
    static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        return formatter
    }()
}
