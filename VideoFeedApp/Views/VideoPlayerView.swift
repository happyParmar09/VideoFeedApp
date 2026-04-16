//
//  VideoPlayerView.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 15/03/26.
//

import SwiftUI
import AVKit

struct VideoPlayerView: View {
    let video: VideoInfo
    let imageRepository: ImageRepository
    let videoCacheManager: VideoCacheManager
    @State private var currentIndex: Int = 0
    @State private var player = AVPlayer()
    @State private var videosThumbnails: [Int: Data] = [:]
    
    init(video: VideoInfo,
         imageRepository: ImageRepository,
         videoCacheManager: VideoCacheManager) {
        self.video = video
        self.imageRepository = imageRepository
        self.videoCacheManager = videoCacheManager
    }
    
    var body: some View {
        VStack(spacing: 0) {
            videoPlayerSection
            
            VStack(alignment: .leading, spacing: 0) {
                headerView
                
                List {
                    let nextUpVideos = Array(video.videos.enumerated())
                        .filter { $0.offset > currentIndex }
                    
                    // Use \.offset as the unique identifier
                    ForEach(nextUpVideos, id: \.offset) { index, url in
                        nextVideoRow(index: index)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .background(Color.black)
        }
        .background(Color.black)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(Color.black, for: .navigationBar)
        .task {
            videosThumbnails = await imageRepository.fetchImages(from: video.thumbnails)
        }
    }
    
    private var videoPlayerSection: some View {
        ZStack {
            Color.black
            VideoPlayer(player: player)
                .onAppear {
                    playVideo(at: currentIndex)
                }
                .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime)) { _ in
                    handleVideoEnded()
                }
        }
        .frame(height: 250)
    }
    
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Next Up")
                .font(.headline)
                .foregroundStyle(.white)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.05))
    }
    
    @ViewBuilder
    private func nextVideoRow(index: Int) -> some View {
        Button {
            withAnimation {
                currentIndex = index
                playVideo(at: index)
            }
        } label: {
            HStack(spacing: 12) {
                // Thumbnail
                Group {
                    if let imageData = videosThumbnails[index],
                       let image = UIImage(data: imageData) {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } else {
                        Color.gray
                    }
                }
                .frame(width: 120, height: 70)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                
                // Details
                VStack(alignment: .leading, spacing: 4) {
                    Text(video.authorName)
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .lineLimit(2)
                }
                Spacer()
            }
            .padding(.vertical, 4)
        }
        .listRowBackground(Color.clear)
        .listRowSeparatorTint(.white.opacity(0.1))
    }
}

// MARK: - Logic
extension VideoPlayerView {
    
    private func playVideo(at index: Int) {
        guard index < video.videos.count else { return }
        let videoURLString = video.videos[index]
        
        let playableURL = videoCacheManager.getPlayableURL(for: videoURLString)
        
        let playerItem = AVPlayerItem(url: playableURL)
        player.replaceCurrentItem(with: playerItem)
        player.play()
        
        let nextIndex = index + 1
        if nextIndex < video.videos.count {
            videoCacheManager.downloadVideo(urlStr: video.videos[nextIndex])
        }
    }
    
    private func handleVideoEnded() {
        let nextIndex = currentIndex + 1
        if nextIndex < video.videos.count {
            currentIndex = nextIndex
            playVideo(at: nextIndex)
        }
    }
}

// MARK: - Helpers
extension Collection {
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

// MARK: Constant
private let nextUpTitle: String = "Next Up"
