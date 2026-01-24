//
//  AppGroupManager.swift
//  Shared
//
//  Manages data sharing between App and Extension using App Groups
//

import Foundation
import Darwin

public class AppGroupManager {
    public static let shared = AppGroupManager()
    
    // App Group identifier - update this to match your App Group
    private let appGroupIdentifier = "group.com.app.AppWithExtension"
    
    // Store observers to prevent deallocation
    private var observers: [String: NotificationObserver] = [:]
    
    private var containerURL: URL? {
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier)
    }
    
    private init() {}
    
    // MARK: - Data Storage
    
    /// Save data to shared container
    public func save<T: Codable>(_ data: T, key: String) throws {
        guard let containerURL = containerURL else {
            throw AppGroupError.containerNotFound
        }
        
        let fileURL = containerURL.appendingPathComponent("\(key).json")
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        
        let encoded = try encoder.encode(data)
        try encoded.write(to: fileURL)
        
        Logger.shared.log("✅ Saved data for key: \(key)", level: .info)
    }
    
    /// Load data from shared container
    public func load<T: Codable>(_ type: T.Type, key: String) throws -> T? {
        guard let containerURL = containerURL else {
            throw AppGroupError.containerNotFound
        }
        
        let fileURL = containerURL.appendingPathComponent("\(key).json")
        
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            Logger.shared.log("⚠️ No data found for key: \(key)", level: .warning)
            return nil
        }
        
        let data = try Data(contentsOf: fileURL)
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(T.self, from: data)
        
        Logger.shared.log("✅ Loaded data for key: \(key)", level: .info)
        return decoded
    }
    
    /// Delete data from shared container
    public func delete(key: String) throws {
        guard let containerURL = containerURL else {
            throw AppGroupError.containerNotFound
        }
        
        let fileURL = containerURL.appendingPathComponent("\(key).json")
        
        if FileManager.default.fileExists(atPath: fileURL.path) {
            try FileManager.default.removeItem(at: fileURL)
            Logger.shared.log("✅ Deleted data for key: \(key)", level: .info)
        }
    }
    
    // MARK: - UserDefaults Sharing
    
    /// Shared UserDefaults for simple key-value storage
    public var sharedUserDefaults: UserDefaults? {
        return UserDefaults(suiteName: appGroupIdentifier)
    }
    
    /// Save simple value to shared UserDefaults
    public func saveValue(_ value: Any, forKey key: String) {
        sharedUserDefaults?.set(value, forKey: key)
        sharedUserDefaults?.synchronize()
        Logger.shared.log("✅ Saved value for key: \(key)", level: .info)
    }
    
    /// Get value from shared UserDefaults
    public func getValue(forKey key: String) -> Any? {
        return sharedUserDefaults?.object(forKey: key)
    }
    
    // MARK: - Notification Center for Real-time Updates
    
    /// Post notification when data changes (works across processes)
    public func notifyDataChanged(key: String) {
        // Post to local NotificationCenter (for same-process communication)
        NotificationCenter.default.post(
            name: NSNotification.Name("AppGroupDataChanged_\(key)"),
            object: nil,
            userInfo: ["key": key]
        )
        
        // Post Darwin notification (for cross-process communication)
        let notificationName = "com.app.AppWithExtension.\(key)" as CFString
        CFNotificationCenterPostNotification(
            CFNotificationCenterGetDarwinNotifyCenter(),
            CFNotificationName(notificationName),
            nil,
            nil,
            true
        )
        
        Logger.shared.log("📢 Posted notification for key: \(key) (Darwin + Local)", level: .info)
    }
    
    /// Start observing Darwin notifications for cross-process updates
    public func startObservingDarwinNotifications(key: String, callback: @escaping () -> Void) {
        // Remove existing observer if any
        stopObservingDarwinNotifications(key: key)
        
        let notificationName = "com.app.AppWithExtension.\(key)" as CFString
        
        // Create and store observer to prevent deallocation
        let observer = NotificationObserver(callback: callback)
        observers[key] = observer
        
        let observerPtr = UnsafeRawPointer(Unmanaged.passUnretained(observer).toOpaque())
        
        CFNotificationCenterAddObserver(
            CFNotificationCenterGetDarwinNotifyCenter(),
            observerPtr,
            { (center, observer, name, object, userInfo) in
                if let observer = observer {
                    let notificationObserver = Unmanaged<NotificationObserver>.fromOpaque(observer).takeUnretainedValue()
                    notificationObserver.callback()
                }
            },
            notificationName,
            nil,
            .deliverImmediately
        )
        
        Logger.shared.log("👂 Started observing Darwin notifications for key: \(key)", level: .info)
    }
    
    /// Stop observing Darwin notifications
    public func stopObservingDarwinNotifications(key: String) {
        if let observer = observers[key] {
            let observerPtr = UnsafeRawPointer(Unmanaged.passUnretained(observer).toOpaque())
            let notificationName = "com.app.AppWithExtension.\(key)" as CFString
            CFNotificationCenterRemoveObserver(
                CFNotificationCenterGetDarwinNotifyCenter(),
                observerPtr,
                CFNotificationName(notificationName),
                nil
            )
            observers.removeValue(forKey: key)
            Logger.shared.log("🛑 Stopped observing Darwin notifications for key: \(key)", level: .info)
        }
    }
}

// Helper class to hold callback
private class NotificationObserver {
    let callback: () -> Void
    init(callback: @escaping () -> Void) {
        self.callback = callback
    }
}

public enum AppGroupError: Error {
    case containerNotFound
    case encodingFailed
    case decodingFailed
    case fileNotFound
}
