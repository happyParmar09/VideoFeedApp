//
//  ImageCacheManager.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 17/03/26.
//
import Foundation

final class ImageCacheManager {
    
    static let shared = ImageCacheManager()
    
    private let cache = NSCache<NSString, NSData>()

    
    private init() {}
    
    func getImage(for key: String) -> Data? {
        return cache.object(forKey: key as NSString) as Data?
    }
    
    func setImage(for key: String, data: Data) {
        cache.setObject(data as NSData, forKey: key as NSString)
    }
    
}
