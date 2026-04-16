//
//  VideoInfo.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 19/03/26.
//
import Foundation
import SwiftData

@Model
final class VideoInfo {
    @Attribute(.unique) var id: Int
    var authorName: String
    var thumbnails: [String]
    var duration: Int
    var videos: [String]
    var createdAt: Date
    
    init(id: Int, authorName: String, thumbnails: [String], duration: Int, videos: [String]) {
        self.id = id
        self.authorName = authorName
        self.thumbnails = thumbnails
        self.duration = duration
        self.videos = videos
        self.createdAt = Date()
    }
}
