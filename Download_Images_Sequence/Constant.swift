//
//  Constant.swift
//  Download_Images_Sequence
//
//  Created by Vishnu Mavawala on 24/03/26.
//

import Foundation

struct Constant {
    struct Urls {
        static var getRandomImageUrl: URL? {
            URL(string: "https://picsum.photos/200/300")
        }
        
        static var randomQuoteUrl: URL? {
            URL(string: "https://jsonplaceholder.typicode.com/posts")
        }
    }
}
