//
//  Model.swift
//  Download_Images_Sequence
//
//  Created by Vishnu Mavawala on 24/03/26.
//

import Foundation

struct RandomImage: Decodable {
    let image: Data
    let quote: String
}

struct RandomQuotes: Decodable {
    let id: Int
    let title: String
    let body: String
}
