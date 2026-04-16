//
//  APIEnum.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 13/03/26.
//

import Foundation

enum APIEnum {
    case fetchVideos
    case feedPagination(with: URL)
    
    private var baseUrl: String {
        switch self {
        case .fetchVideos:
            return "https://api.pexels.com/videos/popular"
        default:
            return ""
        }
    }
    
    var url: URL? {
        switch self {
        case .fetchVideos:
            return URL(string: baseUrl)
        case .feedPagination(let url):
            return url
        }
    }
}
