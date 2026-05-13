//
//  ViewModel.swift
//  Download_Images_Sequence
//
//  Created by Vishnu Mavawala on 24/03/26.
//

import Foundation
import UIKit
import Combine

class RandomImageListViewModel: ObservableObject {
    
    @Published var randomImageList: [RandomImageViewModel] = []
    
    func getRandomImage(ids: [Int]) async throws {
//        do {
//            let randomImages = try await WebServices().getRandomImages(ids: ids)
//            randomImageList = randomImages.map(RandomImageViewModel.init)
//        } catch {
//            print(error)
//        }
        
        let webServices = WebServices()
        
        try await withThrowingTaskGroup(of: (Int, RandomImage).self) { group in
            for id in ids {
                group.addTask {
                    return (id, try await webServices.getRandomImage(id: id))
                }
            }
            
            for try await (_, RandomImage) in group {
                randomImageList.append(RandomImageViewModel(randomImage: RandomImage))
            }
        }
    }
    
    /// Download Images in Advance
    @Published var image: UIImage?
    
    func fetchImage(url: URL) async {
        do {
            let (bytes, response) = try await URLSession.shared.bytes(from: url)
            
            let expectedLength: Int64? = response.expectedContentLength > 0 ? response.expectedContentLength : nil
            if expectedLength == nil {
                print("Unknown content length")
            }

            var received: Int64 = 0
            var data = Data()

            // CGImageSourceCreateIncremental returns a non-optional CGImageSource
            let source = CGImageSourceCreateIncremental(nil)

            // We'll accumulate bytes into a buffer of approximately 4096 bytes before updating the image source
            var buffer = Data()
            let targetChunkSize = 4096

            do {
                for try await byte in bytes {
                    buffer.append(byte)
                    received += 1

                    if buffer.count >= targetChunkSize {
                        // Append buffered data to the full data store
                        data.append(buffer)
                        buffer.removeAll(keepingCapacity: true)

                        // Update image source incrementally
                        CGImageSourceUpdateData(source, data as CFData, false)

                        // Try to create partial image
                        if let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) {
                            let uiImage = UIImage(cgImage: cgImage)
                            self.image = uiImage
                        }

                        if let expectedLength {
                            let progress = Double(received) / Double(expectedLength)
                            print("Progress: \(progress)")
                        } else {
                            print("Received: \(received) bytes")
                        }
                    }
                }

                // Append any remaining buffered data
                if !buffer.isEmpty {
                    data.append(buffer)
                    buffer.removeAll(keepingCapacity: false)

                    // Final incremental update before marking finished
                    CGImageSourceUpdateData(source, data as CFData, false)

                    if let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) {
                        let uiImage = UIImage(cgImage: cgImage)
                        self.image = uiImage
                    }
                }

                // Mark as finished
                CGImageSourceUpdateData(source, data as CFData, true)
            } catch {
                print("Download error:", error)
            }
        } catch {
            print("Download error:", error)
        }
    }
}

struct RandomImageViewModel: Identifiable {
    let id = UUID()
    let randomImage: RandomImage
    
    var image: UIImage? {
        UIImage(data: randomImage.image)
    }
    var quote: String {
        randomImage.quote
    }
}

