//
//  WebServices.swift
//  Download_Images_Sequence
//
//  Created by Vishnu Mavawala on 24/03/26.
//

import Foundation

enum NetworkError: Error {
    case badUrl
    case invalidImageId(_ id: Int)
    case decordError
}

class WebServices {
    func getRandomImages(ids: [Int]) async throws -> [RandomImage] {
        var randomImages: [RandomImage] = []
        
        for id in ids {
            let randomImage = try await getRandomImage(id: id)
            randomImages.append(randomImage)
            print(id)
        }
        
        return randomImages
    }
    
    func getRandomImage(id: Int) async throws -> RandomImage {
        guard let imageUrl = Constant.Urls.getRandomImageUrl,
              let quoteUrl = Constant.Urls.randomQuoteUrl else {
            throw NetworkError.badUrl
        }
        
        async let (imageData, _) = URLSession.shared.data(from: imageUrl)
        async let (quoteData, _) = URLSession.shared.data(from: quoteUrl)
        
        guard let quote = try? JSONDecoder().decode([RandomQuotes].self, from: try await quoteData) else {
            throw NetworkError.decordError
        }
        
        return RandomImage(image: try await imageData, quote: quote[id].title)
    }
}
