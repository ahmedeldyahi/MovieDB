//
//  ErrorView.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 14/02/2025.
//

import SwiftUI

struct ErrorView: View {
    let title: String
    private(set) var imageName: String = "film"
    private(set) var buttonAction: String = "Try Again"
    private(set) var action: (() -> Void)? = nil
    
    init(title: String,
         imageName: String = "film",
         buttonAction: String = "Try Again",
         action: ( () -> Void)? = nil) {
        self.title = title
        self.imageName = imageName
        self.buttonAction = buttonAction
        self.action = action
    }
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: imageName)
                .font(.system(size: 40))
                .foregroundColor(.secondary)
                .accessibilityHidden(true)
            
            Text(title)
                .font(.title2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            if let retryAction = action {
                Button(buttonAction, action: retryAction)
                    .buttonStyle(.borderedProminent)
                
            }
        }
        .padding()
        .accessibilityElement(children: .combine)
    }
}
