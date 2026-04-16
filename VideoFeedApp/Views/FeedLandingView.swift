//
//  FeedLandingView.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 14/03/26.
//

import SwiftUI

struct FeedLandingView: View {
    let viewModel: FeedViewModel = FeedViewModel(
        videoRepository: VideoRepository(apiService: APIService.shared,
                                         dbService: DataBaseManager.shared)
    )
    let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)
    
    init() {
        Utility.shared.setNavBarColor()
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                Group {
                    switch viewModel.screenState {
                    case .loading:
                        progressView
                    case .loaded, .paginationCallInProgress, .paginationFailed(_):
                        successView
                    case .failed(let networkError):
                        errorView(error: networkError)
                    }
                }
            }
            .padding(.horizontal, 8)
            .navigationTitle(navigationTiltle)
            .background(.black)
        }
        .onAppear {
            viewModel.fetchVideoFeedWithPublisher()
        }
//        .task {
//            await viewModel.fetchVideoFeedData()
//        }
    }
    
    private var progressView: some View {
        ProgressView()
            .tint(.white)
            .padding()
            .frame(maxWidth: .infinity)
    }
    
    private var successView: some View {
        ScrollView {
            VStack {
                LazyVGrid(columns: columns, spacing: 10) {
                    
                    ForEach(Array(viewModel.videos.enumerated()), id: \.offset) { index, video in
                        NavigationLink(destination: VideoPlayerView(video: video,
                                                                    imageRepository: ImageRepository(),
                                                                    videoCacheManager: VideoCacheManager.shared)) {
                            
                            VideoCardView(video: video, imageRepository: ImageRepository())
                                .onAppear {
                                    if video.id == viewModel.videos.last?.id {
                                        Task {
                                            await viewModel.loadMoreVideos()
                                        }
                                    }
                                }
                            
                        }
                        .buttonStyle(.plain)
                        
                    }
                    
                }
                .padding(.horizontal, 8)
                
                if viewModel.screenState == .paginationCallInProgress {
                    progressView
                }
                
                if case .paginationFailed(let error) = viewModel.screenState {
                    errorView(error: error)
                }
            }
        }
    }
    
    @ViewBuilder
    func errorView(error: NetworkError) -> some View {
        if let message = error.errorDescription, message.isEmpty == false {
            Text(message)
                .foregroundColor(.red)
                .multilineTextAlignment(.center)
        }
    }
}

// MARK: Constans
private let navigationTiltle: String = "Video Feed"
