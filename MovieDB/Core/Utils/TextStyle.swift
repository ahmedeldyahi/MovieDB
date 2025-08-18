//
//  TextStyle.swift
//  MovieDB
//
//  Created by Ahmed Eldyahi on 18/08/2025.
//

import SwiftUICore

extension Text {
   func titleStyle() -> Text {
       self.font(.title2)
           .bold()
           .foregroundColor(.white)
   }
   func subtitleStyle() -> Text {
       self.font(.subheadline)
           .foregroundColor(.gray)
   }
   func bodyStyle() -> Text {
       self.font(.body)
           .foregroundColor(.white)
   }
   func headlineStyle() -> Text {
       self.font(.headline)
           .foregroundColor(.white)
   }
}
