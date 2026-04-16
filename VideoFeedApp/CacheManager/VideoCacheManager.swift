//
//  VideoCacheManager.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 19/03/26.
//


import Foundation
import AVFoundation
import Combine

class VideoCacheManager: NSObject, ObservableObject {
    static let shared = VideoCacheManager()
    
    private var downloadSession: AVAssetDownloadURLSession!
    private var activeDownloads: [AVAssetDownloadTask: String] = [:]
    
    override private init() {
        super.init()
        let configuration = URLSessionConfiguration.background(withIdentifier: "com.yourapp.video.downloader")
        // Create the session that handles the actual background downloading
        downloadSession = AVAssetDownloadURLSession(configuration: configuration,
                                                    assetDownloadDelegate: self,
                                                    delegateQueue: .main)
    }
    
    // MARK: - Public API
    
    /// Checks if a video is already cached. If so, returns the local URL. 
    /// Otherwise, returns the original remote URL.
    func getPlayableURL(for remoteURLString: String) -> URL {
        guard let remoteURL = URL(string: remoteURLString) else { 
            return URL(string: "about:blank")! 
        }
        
        let localURL = getLocalFileURL(for: remoteURLString)
        
        if FileManager.default.fileExists(atPath: localURL.path) {
            print("Playing from CACHE: \(localURL.path)")
            return localURL
        }
        
        print("Playing from REMOTE: \(remoteURLString)")
        return remoteURL
    }
    
    /// Starts downloading a video for offline use
    func downloadVideo(urlStr: String) {
        guard let url = URL(string: urlStr), 
              !FileManager.default.fileExists(atPath: getLocalFileURL(for: urlStr).path) else {
            return
        }
        
        let asset = AVURLAsset(url: url)
        guard let task = downloadSession.makeAssetDownloadTask(asset: asset,
                                                              assetTitle: url.lastPathComponent,
                                                              assetArtworkData: nil,
                                                              options: nil) else { return }
        
        activeDownloads[task] = urlStr
        task.resume()
    }

    // MARK: - Private Helpers
    
    /// Generates a unique local file path based on the filename of the URL
    private func getLocalFileURL(for urlString: String) -> URL {
        let fileManager = FileManager.default
        let urls = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)
        let appSupportDir = urls[0].appendingPathComponent("VideoCache", isDirectory: true)
        
        // Create directory if it doesn't exist
        try? fileManager.createDirectory(at: appSupportDir, withIntermediateDirectories: true)
        
        let fileName = URL(string: urlString)?.lastPathComponent ?? "video_\(urlString.hashValue).mp4"
        return appSupportDir.appendingPathComponent(fileName)
    }
}

// MARK: - AVAssetDownloadDelegate
extension VideoCacheManager: AVAssetDownloadDelegate {
    
    func urlSession(_ session: URLSession, assetDownloadTask: AVAssetDownloadTask, didFinishDownloadingTo location: URL) {
        guard let remoteURLString = activeDownloads[assetDownloadTask] else { return }
        
        let destinationURL = getLocalFileURL(for: remoteURLString)
        
        do {
            // Remove existing file if any
            if FileManager.default.fileExists(atPath: destinationURL.path) {
                try FileManager.default.removeItem(at: destinationURL)
            }
            // Move the temporary download to our permanent Cache folder
            try FileManager.default.moveItem(at: location, to: destinationURL)
            print("Download finished and saved to: \(destinationURL.path)")
        } catch {
            print("File error: \(error.localizedDescription)")
        }
    }
    
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if let error = error {
            print("Download failed: \(error.localizedDescription)")
        }
        activeDownloads.removeValue(forKey: task as! AVAssetDownloadTask)
    }
}
