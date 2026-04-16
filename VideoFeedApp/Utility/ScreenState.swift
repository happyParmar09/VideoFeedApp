//
//  ScreenState.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 14/03/26.
//
import Foundation

enum ScreenState {
    case loading
    case loaded
    case failed(NetworkError)
    case paginationCallInProgress
    case paginationFailed(NetworkError)
    
    static func == (lhs: ScreenState, rhs: ScreenState) -> Bool {
        switch (lhs, rhs) {
        case (.loading, .loading),
             (.loaded, .loaded),
             (.paginationCallInProgress, .paginationCallInProgress):
            return true
        case (.failed(let lhsError), .failed(let rhsError)):
            return lhsError == rhsError
        case (.paginationFailed(let lhsError), .paginationFailed(let rhsError)):
            return lhsError == rhsError
        default:
            return false
        }
    }
}
