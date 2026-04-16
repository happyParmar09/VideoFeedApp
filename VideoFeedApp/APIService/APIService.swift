//
//  APIService.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 13/03/26.
//
import Foundation
import Combine

final class APIService {
    
    static let shared = APIService()
    private init() {}
    
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        return decoder
    }()
    
    private let urlSession: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        let session = URLSession(configuration: config)
        return session
    }()
    
    func fetchDataWithPublisher<T: Decodable>(for api: APIEnum) -> AnyPublisher<T, NetworkError> {
        guard let url = api.url else {
            return Fail(error: NetworkError.invalidURL).eraseToAnyPublisher()
        }
        
        let request = createRequest(url: url)
        
        return urlSession.dataTaskPublisher(for: request)
            .mapError { error in
                NetworkError.requestFailed(error: error)
            }
            .tryMap { (data, response) in
                try self.validate(response)
                return data
            }
            .decode(type: T.self, decoder: decoder)
            .mapError { error in
                if let decodingError = error as? DecodingError {
                    return NetworkError.decodingError(error: decodingError)
                }
                return error as? NetworkError ?? .unknownError
            }
            .eraseToAnyPublisher()
            
    }
        
    func fetchData<T: Decodable>(for api: APIEnum, type: T.Type) async throws -> T {
        guard let url = api.url else {
            throw NetworkError.invalidURL
        }
        
        let request = createRequest(url: url)
        
        do {
            let (data, response) = try await urlSession.data(for: request)
            
            try validate(response)
            
            return try decoder.decode(T.self, from: data)
            
        } catch let error as DecodingError {
            throw NetworkError.decodingError(error: error)
        } catch {
            throw NetworkError.requestFailed(error: error)
        }
    }
    
    func fetchImage(for urlStr: String) async throws -> Data {
        guard let url = URL(string: urlStr) else {
            throw NetworkError.invalidURL
        }
        
        let request = createRequest(url: url, isJSON: false)
        
        do {
            let (data, response) = try await urlSession.data(for: request)
            
            try validate(response)
            
            return data
        } catch {
            throw NetworkError.requestFailed(error: error)
        }
    }
    
    private func createRequest(
        url: URL,
        method: String = "GET",
        body: Encodable? = nil,
        headers: [String: String] = [:],
        isJSON: Bool = true
    ) -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = 20.0
        
        if isJSON {
            request.addValue("application/json", forHTTPHeaderField: "Accept")
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        
        headers.forEach { key, value in
            request.addValue(value, forHTTPHeaderField: key)
        }
        
        if let body = body {
            do {
                request.httpBody = try JSONEncoder().encode(body)
            } catch {
                assertionFailure("Encoding failed: \(error)")
            }
        }
        
        return request
    }
    
    private func validate(_ response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.unknownError
        }
        
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw NetworkError.serverError(statusCode: httpResponse.statusCode)
        }
    }
}
