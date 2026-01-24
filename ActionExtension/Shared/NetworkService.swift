//
//  NetworkService.swift
//  Shared
//
//  Network service that works on simulator and device
//

import Foundation

public struct NetworkResponse {
    public let data: Data?
    public let response: URLResponse?
    public let error: Error?
    
    public var statusCode: Int? {
        guard let httpResponse = response as? HTTPURLResponse else { return nil }
        return httpResponse.statusCode
    }
    
    public var isSuccess: Bool {
        guard let statusCode = statusCode else { return false }
        return statusCode >= 200 && statusCode < 300
    }
}

public class NetworkService {
    public static let shared = NetworkService()
    
    private let session: URLSession
    private let timeout: TimeInterval = 30.0
    
    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = timeout
        configuration.timeoutIntervalForResource = timeout
        configuration.waitsForConnectivity = true
        
        // Enable caching for better simulator testing
        configuration.urlCache = URLCache(memoryCapacity: 10 * 1024 * 1024, diskCapacity: 50 * 1024 * 1024)
        
        self.session = URLSession(configuration: configuration)
    }
    
    // MARK: - GET Request
    
    public func get(url: String, headers: [String: String]? = nil) async throws -> NetworkResponse {
        guard let url = URL(string: url) else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        if let headers = headers {
            for (key, value) in headers {
                request.setValue(value, forHTTPHeaderField: key)
            }
        }
        
        Logger.shared.logRequest(url: url.absoluteString, method: "GET", headers: headers)
        
        do {
            let (data, response) = try await session.data(for: request)
            Logger.shared.logResponse(url: url.absoluteString, statusCode: (response as? HTTPURLResponse)?.statusCode ?? 0, data: data)
            return NetworkResponse(data: data, response: response, error: nil)
        } catch {
            Logger.shared.logError(error, context: "GET \(url.absoluteString)")
            throw error
        }
    }
    
    // MARK: - POST Request
    
    public func post(url: String, body: Data? = nil, headers: [String: String]? = nil) async throws -> NetworkResponse {
        guard let url = URL(string: url) else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = body
        
        var allHeaders = headers ?? [:]
        if body != nil && !allHeaders.keys.contains("Content-Type") {
            allHeaders["Content-Type"] = "application/json"
        }
        
        for (key, value) in allHeaders {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        Logger.shared.logRequest(url: url.absoluteString, method: "POST", headers: allHeaders)
        
        if let body = body, let bodyString = String(data: body, encoding: .utf8) {
            Logger.shared.log("📤 Request Body: \(bodyString)", level: .debug)
        }
        
        do {
            let (data, response) = try await session.data(for: request)
            Logger.shared.logResponse(url: url.absoluteString, statusCode: (response as? HTTPURLResponse)?.statusCode ?? 0, data: data)
            return NetworkResponse(data: data, response: response, error: nil)
        } catch {
            Logger.shared.logError(error, context: "POST \(url.absoluteString)")
            throw error
        }
    }
    
    // MARK: - POST with JSON
    
    public func postJSON<T: Codable>(url: String, object: T, headers: [String: String]? = nil) async throws -> NetworkResponse {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        
        do {
            let jsonData = try encoder.encode(object)
            return try await post(url: url, body: jsonData, headers: headers)
        } catch {
            Logger.shared.logError(error, context: "Encoding JSON for POST")
            throw NetworkError.encodingFailed
        }
    }
    
    // MARK: - Test Endpoint (for simulator testing)
    
    /// Test endpoint that always works - perfect for simulator testing
    public func testConnection() async throws -> NetworkResponse {
        // Using httpbin.org which is great for testing
        return try await get(url: "https://httpbin.org/get")
    }
}

public enum NetworkError: Error, LocalizedError {
    case invalidURL
    case encodingFailed
    case decodingFailed
    case noData
    case networkError(Error)
    
    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .encodingFailed:
            return "Failed to encode data"
        case .decodingFailed:
            return "Failed to decode data"
        case .noData:
            return "No data received"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}
