//
//  NetworkViewModel.swift
//  AppWithExtension
//
//  ViewModel for managing network requests and data sharing
//

import SwiftUI
import Combine
import UIKit

@MainActor
class NetworkViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var lastResponse: NetworkResponse?
    @Published var sharedMessages: [SharedMessage] = []
    @Published var requestHistory: [NetworkRequestModel] = []
    
    private var cancellables = Set<AnyCancellable>()
    private var pollingTimer: Timer?
    
    init() {
        Logger.shared.log("📱 App: NetworkViewModel initialized", level: .info)
    }
    
    deinit {
        pollingTimer?.invalidate()
    }
    
    // MARK: - Network Testing
    
    func testNetworkRequest(url: String) async {
        isLoading = true
        Logger.shared.log("📱 App: Starting network test for \(url)", level: .info)
        
        do {
            let response = try await NetworkService.shared.get(url: url)
            self.lastResponse = response
            
            // Save request to history
            let request = NetworkRequestModel(url: url, method: "GET")
            requestHistory.insert(request, at: 0)
            saveRequestHistory()
            
            Logger.shared.log("📱 App: Network test completed successfully", level: .success)
        } catch {
            Logger.shared.logError(error, context: "Network test")
            self.lastResponse = NetworkResponse(data: nil, response: nil, error: error)
        }
        
        isLoading = false
    }
    
    // MARK: - Data Sharing
    
    func sendMessageToExtension(_ message: String) {
        Logger.shared.log("📱 App: Sending message to extension: \(message)", level: .info)
        
        let sharedMessage = SharedMessage(message: message, sender: "App")
        
        do {
            // Save message
            var messages = try AppGroupManager.shared.load([SharedMessage].self, key: "sharedMessages") ?? []
            messages.insert(sharedMessage, at: 0)
            try AppGroupManager.shared.save(messages, key: "sharedMessages")
            
            // Also save in UserDefaults for quick access
            AppGroupManager.shared.saveValue(message, forKey: "lastMessageFromApp")
            AppGroupManager.shared.saveValue(Date().timeIntervalSince1970, forKey: "lastMessageTimestamp")
            
            // Notify extension
            AppGroupManager.shared.notifyDataChanged(key: "sharedMessages")
            
            Logger.shared.logDataTransfer(direction: "App → Extension", key: "sharedMessages")
            Logger.shared.log("📱 App: Message sent successfully", level: .success)
        } catch {
            Logger.shared.logError(error, context: "Sending message to extension")
        }
    }
    
    func loadSharedData() {
        Logger.shared.log("📱 App: Loading shared data", level: .info)
        
        // Load messages
        do {
            if let messages = try AppGroupManager.shared.load([SharedMessage].self, key: "sharedMessages") {
                self.sharedMessages = messages
                Logger.shared.log("📱 App: Loaded \(messages.count) messages", level: .success)
            }
        } catch {
            Logger.shared.logError(error, context: "Loading shared messages")
        }
        
        // Load request history
        loadRequestHistory()
    }
    
    func startListeningForUpdates() {
        // Listen for local notifications (same process)
        NotificationCenter.default.publisher(for: NSNotification.Name("AppGroupDataChanged_sharedMessages"))
            .sink { [weak self] _ in
                Logger.shared.log("📱 App: Received local notification", level: .info)
                Task { @MainActor in
                    self?.loadSharedData()
                }
            }
            .store(in: &cancellables)
        
        // Listen for Darwin notifications (cross-process from extension)
        AppGroupManager.shared.startObservingDarwinNotifications(key: "sharedMessages") { [weak self] in
            Logger.shared.log("📱 App: Received Darwin notification from extension", level: .info)
            Task { @MainActor in
                self?.loadSharedData()
            }
        }
        
        // Also check when app becomes active (fallback)
        NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)
            .sink { [weak self] _ in
                Logger.shared.log("📱 App: App entering foreground, checking for updates", level: .info)
                Task { @MainActor in
                    self?.loadSharedData()
                }
            }
            .store(in: &cancellables)
        
        // Lightweight polling as additional fallback (every 3 seconds when app is active)
        // This helps on simulators where Darwin notifications might not work perfectly
        pollingTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            // Only poll if app is in foreground
            if UIApplication.shared.applicationState == .active {
                Task { @MainActor in
                    self.loadSharedData()
                }
            }
        }
        
        Logger.shared.log("📱 App: Started listening for updates (Darwin + Local + Polling)", level: .info)
    }
    
    // MARK: - Request History
    
    private func saveRequestHistory() {
        do {
            let history = RequestHistory(requests: requestHistory)
            try AppGroupManager.shared.save(history, key: "requestHistory")
        } catch {
            Logger.shared.logError(error, context: "Saving request history")
        }
    }
    
    private func loadRequestHistory() {
        do {
            if let history = try AppGroupManager.shared.load(RequestHistory.self, key: "requestHistory") {
                self.requestHistory = history.requests
                Logger.shared.log("📱 App: Loaded \(history.requests.count) requests from history", level: .info)
            }
        } catch {
            Logger.shared.logError(error, context: "Loading request history")
        }
    }
}
