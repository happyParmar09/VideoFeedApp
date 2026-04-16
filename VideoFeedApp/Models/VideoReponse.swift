//
//  VideoReponse.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 13/03/26.
//
import Foundation

struct FeedResponse: Decodable {
    let videos: [VideoContent]

    let nextPageURL: String?
    
    enum CodingKeys: String, CodingKey {
        case videos
        case nextPageURL = "next_page"
    }
}

struct VideoContent: Decodable, Identifiable, Hashable {
    let id: Int
    let author: Author
    let thumbnailURL: String
    let duration: Int
    let videosList: [Video]
    let videosThumbnails: [VideoThumbnail]
    
    enum CodingKeys: String, CodingKey {
        case id
        case author = "user"
        case thumbnailURL = "image"
        case duration
        case videosList = "video_files"
        case videosThumbnails = "video_pictures"
    }
    
    static func == (lhs: VideoContent, rhs: VideoContent) -> Bool {
        lhs.id == rhs.id
    }
}

struct Video: Decodable, Identifiable, Hashable {
    let id: Int
    let videoURL: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case videoURL = "link"
    }
}


struct VideoThumbnail: Decodable, Identifiable, Hashable {
    let id: Int
    let picture: String
}

struct Author: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let pageURL: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case pageURL = "url"
    }
    
    static func == (lhs: Author, rhs: Author) -> Bool {
        lhs.id == rhs.id
    }
}
