//
//  VideoCardView.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 14/03/26.
//
import SwiftUI

struct VideoCardView: View {
    let video: VideoInfo
    let imageRepository: ImageRepository
    @State var imageData: Data?
    
    init(video: VideoInfo, imageRepository: ImageRepository) {
        self.video = video
        self.imageRepository = imageRepository
    }
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            thumbnailView
            
            LinearGradient(
                colors: [.black.opacity(0.6), .clear, .black.opacity(0.6)],
                startPoint: .top,
                endPoint: .bottom
            )
            
            VStack {
                HStack {
                    Text(video.authorName)
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Spacer()
                }
                
                Spacer()
                
                HStack {
                    Spacer()
                    Text("\(video.duration)s")
                        .font(.caption2.monospacedDigit())
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.black.opacity(0.5))
                        .cornerRadius(4)
                        .foregroundStyle(.white)
                }
            }
            .padding(8)
        }
        .frame(width: 120, height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(.white.opacity(0.1), lineWidth: 1)
        )
        .task {
            imageData = await imageRepository.fetchImageData(from: video.thumbnails.first ?? "")
        }
    }
    
    @ViewBuilder
    private var thumbnailView: some View {
        if let imageData = imageData,
            let image = UIImage(data: imageData) {
            Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 120, height: 200)
        } else {
            Color.gray
        }
    }
}
