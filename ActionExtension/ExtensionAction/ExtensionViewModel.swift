//
//  ExtensionViewModel.swift
//  ExtensionAction
//
//  ViewModel for extension network and data operations
//

import Foundation

class ExtensionViewModel {
    var onResponseReceived: ((NetworkResponse) -> Void)?
    var onMessageReceived: ((String) -> Void)?
    
    init() {
        Logger.shared.log("🔌 Extension: ExtensionViewModel initialized", level: .info)
        startListeningForUpdates()
    }
    
    // MARK: - Network Testing
    
    func testNetworkRequest() async {
        Logger.shared.log("🔌 Extension: Starting network test", level: .info)
        
        do {
            // Test with httpbin.org - works great on simulator
            let response = try await NetworkService.shared.testConnection()
            
            // Save request to shared history
            let request = NetworkRequestModel(url: "https://httpbin.org/get", method: "GET")
            saveRequestToHistory(request)
            
            // Save response
            if let data = response.data, let dataString = String(data: data, encoding: .utf8) {
                let responseModel = NetworkResponseModel(
                    requestId: request.id,
                    statusCode: response.statusCode ?? 0,
                    data: dataString
                )
                saveResponseToHistory(responseModel)
            }
            
            Logger.shared.log("🔌 Extension: Network test completed", level: .success)
            onResponseReceived?(response)
        } catch {
            Logger.shared.logError(error, context: "Extension network test")
            let errorResponse = NetworkResponse(data: nil, response: nil, error: error)
            onResponseReceived?(errorResponse)
        }
    }
    
    // MARK: - Data Sharing
    
    func sendMessageToApp(_ message: String) {
        Logger.shared.log("🔌 Extension: Sending message to app: \(message)", level: .info)
        
        let sharedMessage = SharedMessage(message: message, sender: "Extension")
        
        do {
            // Save message
            var messages = try AppGroupManager.shared.load([SharedMessage].self, key: "sharedMessages") ?? []
            messages.insert(sharedMessage, at: 0)
            try AppGroupManager.shared.save(messages, key: "sharedMessages")
            
            // Also save in UserDefaults for quick access
            AppGroupManager.shared.saveValue(message, forKey: "lastMessageFromExtension")
            AppGroupManager.shared.saveValue(Date().timeIntervalSince1970, forKey: "lastExtensionMessageTimestamp")
            
            // Notify app
            AppGroupManager.shared.notifyDataChanged(key: "sharedMessages")
            
            Logger.shared.logDataTransfer(direction: "Extension → App", key: "sharedMessages")
            Logger.shared.log("🔌 Extension: Message sent successfully", level: .success)
        } catch {
            Logger.shared.logError(error, context: "Sending message to app")
        }
    }
    
    private func startListeningForUpdates() {
        // Listen for notifications from app
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("AppGroupDataChanged_sharedMessages"),
            object: nil,
            queue: .main
        ) { [weak self] notification in
            Logger.shared.log("🔌 Extension: Received notification of data change", level: .info)
            self?.loadMessagesFromApp()
        }
    }
    
    private func loadMessagesFromApp() {
        if let lastMessage = AppGroupManager.shared.getValue(forKey: "lastMessageFromApp") as? String {
            onMessageReceived?(lastMessage)
        }
    }
    
    // MARK: - Request History
    
    private func saveRequestToHistory(_ request: NetworkRequestModel) {
        do {
            var history = try AppGroupManager.shared.load(RequestHistory.self, key: "requestHistory") ?? RequestHistory()
            history.requests.insert(request, at: 0)
            // Keep only last 50 requests
            if history.requests.count > 50 {
                history.requests = Array(history.requests.prefix(50))
            }
            try AppGroupManager.shared.save(history, key: "requestHistory")
        } catch {
            Logger.shared.logError(error, context: "Saving request to history")
        }
    }
    
    private func saveResponseToHistory(_ response: NetworkResponseModel) {
        do {
            var history = try AppGroupManager.shared.load(RequestHistory.self, key: "requestHistory") ?? RequestHistory()
            history.responses.insert(response, at: 0)
            // Keep only last 50 responses
            if history.responses.count > 50 {
                history.responses = Array(history.responses.prefix(50))
            }
            try AppGroupManager.shared.save(history, key: "requestHistory")
        } catch {
            Logger.shared.logError(error, context: "Saving response to history")
        }
    }
}
