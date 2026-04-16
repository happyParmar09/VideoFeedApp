//
//  VideoRepository.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 19/03/26.
//
import Foundation
import Combine

@MainActor
final class VideoRepository {
    private let apiService: APIService
    private let dbService: DataBaseManager
    private var feedData: FeedResponse? = nil
    
    private let cancellables = Set<AnyCancellable>()
    
    init(apiService: APIService,
         dbService: DataBaseManager) {
        self.apiService = apiService
        self.dbService = dbService
    }
    
    func fetchVideosFromPublisher() -> AnyPublisher<[VideoInfo], NetworkError> {
        return apiService.fetchDataWithPublisher(for: .fetchVideos)
            .handleEvents(receiveOutput: { [weak self] (data: FeedResponse) in
                self?.feedData = data
                self?.saveVideosToDataBase(data.videos)
            })
            .tryMap { _ in
                try self.fetchFromLocal()
            }
            .mapError { error in
                error as? NetworkError ?? .unknownError
            }
            .eraseToAnyPublisher()
    }
    
    func fetchVideos() async throws -> [VideoInfo] {
        let localVideos = try fetchFromLocal()
        
        do {
            let data: FeedResponse = try await apiService.fetchData(for: .fetchVideos, type: FeedResponse.self)
            feedData = data
            saveVideosToDataBase(data.videos)
            
            return try fetchFromLocal()
        } catch {
            if !localVideos.isEmpty {
                return localVideos
            }
            throw error
        }
    }
    
    func loadMoreVideos() async throws -> [VideoInfo] {
        guard let nextPageURL = feedData?.nextPageURL else {
            return try fetchFromLocal()
        }
        
        do {
            guard let url = URL(string: nextPageURL) else { throw NetworkError.invalidURL }
            let data: FeedResponse = try await apiService.fetchData(for: .feedPagination(with: url), type: FeedResponse.self)
            feedData = data
            saveVideosToDataBase(data.videos)
            
            return try fetchFromLocal()
        } catch {
            throw error
        }
    }
    
    func saveVideosToDataBase(_ videos: [VideoContent]) {
        for video in videos {
            let videosList: [String] = video.videosList.map { $0.videoURL }
            let thumbnailList: [String] = video.videosThumbnails.map { $0.picture }
            let videoInfo = VideoInfo(
                id: video.id,
                authorName: video.author.name,
                thumbnails: thumbnailList,
                duration: video.duration,
                videos: videosList
            )
            dbService.insert(videoInfo)
        }
    }
    
    private func fetchFromLocal() throws -> [VideoInfo] {
        // Sort by createdAt so the feed doesn't jump around
        return try dbService.fetch(
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )
    }
}

