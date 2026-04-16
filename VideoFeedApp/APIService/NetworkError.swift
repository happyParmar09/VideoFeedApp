//
//  NetworkError.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 13/03/26.
//

import Foundation

enum NetworkError: LocalizedError, Equatable {
    
    case invalidURL
    case invalidResponse
    case serverError(statusCode: Int)
    case decodingError(error: Error)
    case requestFailed(error: Error)
    case unknownError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The provided URL is invalid."
        case .invalidResponse:
            return "Invalid response from the server."
        case .serverError(let statusCode):
            return "Server returned an error with status code \(statusCode)."
        case .decodingError(let error):
            return "Failed to decode the response: \(error.localizedDescription)"
        case .requestFailed(error: let error):
            return "Request Failed: \(error.localizedDescription)"
        case .unknownError:
            return "An unknown network error occurred."
        }
    }
    
    static func == (lhs: NetworkError, rhs: NetworkError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidURL, .invalidURL):
            return true
        case (.invalidResponse, .invalidResponse):
            return true
        case (.serverError(let lhsCode), .serverError(let rhsCode)):
            return lhsCode == rhsCode
        case (.decodingError, .decodingError):
            return true
        case (.requestFailed, .requestFailed):
            return true
        default:
            return false
        }
    }
    
}
