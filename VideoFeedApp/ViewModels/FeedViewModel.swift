//
//  FeedViewModel.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 14/03/26.
//
import Foundation
import Observation
import Combine

@MainActor
@Observable
class FeedViewModel {
    var videos: [VideoInfo] = []
    var screenState: ScreenState = .loading
    let videoRepository: VideoRepository
    private var cancellables = Set<AnyCancellable>()
    
    init(videoRepository: VideoRepository) {
        self.videoRepository = videoRepository
    }
    
    func fetchVideoFeedWithPublisher() {
        screenState = .loading
        
        videoRepository.fetchVideosFromPublisher()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let networkError) = completion {
                    self?.screenState = .failed(networkError)
                }
            } receiveValue: { [weak self] videoList in
                self?.videos = videoList
                self?.screenState = .loaded
            }
            .store(in: &cancellables)

    }
    
    func fetchVideoFeedData() async {
        screenState = .loading
        
        do {
            let newVideos = try await videoRepository.fetchVideos()
            videos = newVideos
            screenState = .loaded
        } catch {
            screenState = .failed(error as? NetworkError ?? .unknownError)
        }
    }
    
    func loadMoreVideos() async {
        
        screenState = .paginationCallInProgress
        
        do {
            let newVideos = try await videoRepository.loadMoreVideos()
            videos = newVideos
            screenState = .loaded
        } catch {
            screenState = .paginationFailed(error as? NetworkError ?? .unknownError)
        }
    }
    
    func checkEvenNumber(num: Int) -> Bool {
        return num % 2 == 0
    }

}
