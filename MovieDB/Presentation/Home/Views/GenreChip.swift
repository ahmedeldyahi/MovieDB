//
//  GenreChip.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 16/08/2025.
//

import SwiftUI

struct GenreChip: View {
    let genre: Genre
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            
            Text(genre.name)
                .padding(.vertical, 4)
                .padding(.horizontal, 16)
                .background(
                    isSelected ? Color.yellow : Color.clear
                )
                .foregroundColor(isSelected ? Color.black : Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.yellow, lineWidth: 1)
                )
                .cornerRadius(20)
        }
        .buttonStyle(.plain)
    }
}
