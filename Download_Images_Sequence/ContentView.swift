//
//  ContentView.swift
//  Download_Images_Sequence
//
//  Created by Vishnu Mavawala on 24/03/26.
//

import SwiftUI

struct ContentView: View {
    
    @StateObject var viewModel = RandomImageListViewModel()
    
    var body: some View {
        
        VStack {
            viewModel.image.map({
                Image(uiImage: $0)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            })
            List(viewModel.randomImageList) { randomImage in
                HStack {
                    randomImage.image.map({
                        Image(uiImage: $0)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    })
                    Text(randomImage.quote)
                }
            }
            .padding()
        }
        .onAppear {
            Task {
                try await viewModel.getRandomImage(ids: Array(1...30))
                await viewModel.fetchImage(url: URL(string: "https://images.unsplash.com/photo-1503023345310-bd7c1de61c7d?fm=jpg&q=100")!)
            }
        }
    }
}

#Preview {
    ContentView()
}
