//
//  SharedDataModels.swift
//  Shared
//
//  Shared data models for App and Extension
//

import Foundation

// MARK: - Network Request Model

public struct NetworkRequestModel: Codable, Identifiable {
    public let id: UUID
    public let url: String
    public let method: String
    public let timestamp: Date
    public let headers: [String: String]?
    public let body: String?
    
    public init(url: String, method: String = "GET", headers: [String: String]? = nil, body: String? = nil) {
        self.id = UUID()
        self.url = url
        self.method = method
        self.timestamp = Date()
        self.headers = headers
        self.body = body
    }
}

// MARK: - Network Response Model

public struct NetworkResponseModel: Codable, Identifiable {
    public let id: UUID
    public let requestId: UUID
    public let statusCode: Int
    public let data: String?
    public let timestamp: Date
    public let error: String?
    
    public init(requestId: UUID, statusCode: Int, data: String? = nil, error: String? = nil) {
        self.id = UUID()
        self.requestId = requestId
        self.statusCode = statusCode
        self.data = data
        self.timestamp = Date()
        self.error = error
    }
}

// MARK: - Shared Message Model

public struct SharedMessage: Codable, Identifiable {
    public let id: UUID
    public let message: String
    public let sender: String // "App" or "Extension"
    public let timestamp: Date
    public let data: [String: String]?
    
    public init(message: String, sender: String, data: [String: String]? = nil) {
        self.id = UUID()
        self.message = message
        self.sender = sender
        self.timestamp = Date()
        self.data = data
    }
}

// MARK: - Request History

public struct RequestHistory: Codable {
    public var requests: [NetworkRequestModel]
    public var responses: [NetworkResponseModel]
    
    public init(requests: [NetworkRequestModel] = [], responses: [NetworkResponseModel] = []) {
        self.requests = requests
        self.responses = responses
    }
}
