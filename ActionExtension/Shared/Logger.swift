//
//  Logger.swift
//  Shared
//
//  Comprehensive logging utility for easy debugging
//

import Foundation
import OSLog

public enum LogLevel: String {
    case debug = "🔍 DEBUG"
    case info = "ℹ️ INFO"
    case warning = "⚠️ WARNING"
    case error = "❌ ERROR"
    case success = "✅ SUCCESS"
}

public class Logger {
    public static let shared = Logger()
    
    private let subsystem = "com.app.AppWithExtension"
    private let category = "NetworkExtension"
    
    #if DEBUG
    private let isDebugMode = true
    #else
    private let isDebugMode = false
    #endif
    
    private init() {}
    
    /// Log message with level
    public func log(_ message: String, level: LogLevel = .info, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = (file as NSString).lastPathComponent
        let timestamp = DateFormatter.logFormatter.string(from: Date())
        let logMessage = "[\(timestamp)] [\(level.rawValue)] [\(fileName):\(line)] \(function) - \(message)"
        
        // Print to console for simulator and debug builds
        if isDebugMode {
            print(logMessage)
        }
        
        // Use OSLog for system logging (visible in Console.app)
        let osLog = OSLog(subsystem: subsystem, category: category)
        let osLogType: OSLogType
        
        switch level {
        case .debug:
            osLogType = .debug
        case .info, .success:
            osLogType = .info
        case .warning:
            osLogType = .default
        case .error:
            osLogType = .error
        }
        
        os_log("%{public}@", log: osLog, type: osLogType, logMessage)
    }
    
    /// Log network request
    public func logRequest(url: String, method: String, headers: [String: String]? = nil) {
        var message = "🌐 REQUEST: \(method) \(url)"
        if let headers = headers, !headers.isEmpty {
            message += "\n📋 Headers: \(headers)"
        }
        log(message, level: .info)
    }
    
    /// Log network response
    public func logResponse(url: String, statusCode: Int, data: Data? = nil) {
        var message = "📥 RESPONSE: \(url) - Status: \(statusCode)"
        if let data = data {
            let dataSize = ByteCountFormatter.string(fromByteCount: Int64(data.count), countStyle: .memory)
            message += " - Size: \(dataSize)"
            
            // Log first 500 characters of response for debugging
            if let string = String(data: data, encoding: .utf8), string.count > 500 {
                message += "\n📄 Preview: \(String(string.prefix(500)))..."
            } else if let string = String(data: data, encoding: .utf8) {
                message += "\n📄 Response: \(string)"
            }
        }
        log(message, level: statusCode >= 200 && statusCode < 300 ? .success : .error)
    }
    
    /// Log error
    public func logError(_ error: Error, context: String = "") {
        let message = "❌ ERROR\(context.isEmpty ? "" : " in \(context)"): \(error.localizedDescription)"
        log(message, level: .error)
        
        if let nsError = error as NSError? {
            log("   Domain: \(nsError.domain), Code: \(nsError.code)", level: .error)
            if !nsError.userInfo.isEmpty {
                log("   UserInfo: \(nsError.userInfo)", level: .error)
            }
        }
    }
    
    /// Log data transfer between app and extension
    public func logDataTransfer(direction: String, key: String, dataSize: Int? = nil) {
        var message = "🔄 DATA TRANSFER [\(direction)]: Key '\(key)'"
        if let size = dataSize {
            let sizeString = ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .memory)
            message += " - Size: \(sizeString)"
        }
        log(message, level: .info)
    }
}

extension DateFormatter {
    static let logFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        return formatter
    }()
}
