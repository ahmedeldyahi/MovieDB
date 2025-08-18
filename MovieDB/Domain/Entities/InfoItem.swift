//
//  InfoItem.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 18/08/2025.
//


struct InfoItem {
    let label: String
    let value: String
    let isLink: Bool
    
    init(label: String, value: String?, isLink: Bool = false) {
        self.label = label
        self.value = value ?? ""
        self.isLink = isLink
    }
}