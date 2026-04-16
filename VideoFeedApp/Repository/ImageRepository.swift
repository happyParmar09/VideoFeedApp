//
//  ImageRepository.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 17/03/26.
//
import Foundation

final class ImageRepository {
    
    let imageCache: ImageCacheManager
    let apiService: APIService
    
    init(imageCache: ImageCacheManager = ImageCacheManager.shared,
         apiService: APIService = APIService.shared) {
        self.imageCache = imageCache
        self.apiService = apiService
    }
    
    func fetchImageData(from url: String) async -> Data? {
        if let imageData = imageCache.getImage(for: url) {
            return imageData
        }
        
        do {
            let imageData = try await apiService.fetchImage(for: url)
            imageCache.setImage(for: url, data: imageData)
            return imageData
        } catch {
            return nil
        }
    }
    
    func fetchImages(from urls: [String]) async -> [Int: Data] {
        await withTaskGroup(of: (Int, Data?).self) { group in
            for (index, url) in urls.enumerated() {
                group.addTask {
                    let data = await self.fetchImageData(from: url)
                    return (index, data)
                }
            }
            
            var results: [Int: Data] = [:]
            for await (index, data) in group {
                if let data = data {
                    results[index] = data
                }
            }
            return results
        }
    }
    
}
