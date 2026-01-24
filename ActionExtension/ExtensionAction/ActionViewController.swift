//
//  ActionViewController.swift
//  ExtensionAction
//
//  Created by Janesh Suthar on 24/01/26.
//

import UIKit
import MobileCoreServices
import UniformTypeIdentifiers

class ActionViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var testButton: UIButton!
    @IBOutlet weak var sendMessageButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var responseTextView: UITextView!
    
    private var extensionViewModel: ExtensionViewModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        Logger.shared.log("🔌 Extension: ActionViewController loaded", level: .info)
        
        setupUI()
        setupViewModel()
        loadSharedData()
        processInputItems()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Setup status label
        statusLabel?.text = "Extension Ready"
        statusLabel?.textColor = .systemBlue
        statusLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        
        // Setup message label
        messageLabel?.text = "No messages from app"
        messageLabel?.textColor = .secondaryLabel
        messageLabel?.numberOfLines = 0
        
        // Setup test button
        testButton?.setTitle("Test Network Request", for: .normal)
        testButton?.backgroundColor = .systemBlue
        testButton?.layer.cornerRadius = 8
        testButton?.addTarget(self, action: #selector(testNetworkTapped), for: .touchUpInside)
        
        // Setup send message button
        sendMessageButton?.setTitle("Send Message to App", for: .normal)
        sendMessageButton?.backgroundColor = .systemGreen
        sendMessageButton?.layer.cornerRadius = 8
        sendMessageButton?.addTarget(self, action: #selector(sendMessageTapped), for: .touchUpInside)
        
        // Setup response text view
        responseTextView?.isEditable = false
        responseTextView?.font = .systemFont(ofSize: 12)
        responseTextView?.backgroundColor = .systemGray6
        responseTextView?.layer.cornerRadius = 8
        responseTextView?.text = "Network responses will appear here..."
    }
    
    private func setupViewModel() {
        extensionViewModel = ExtensionViewModel()
        extensionViewModel?.onResponseReceived = { [weak self] response in
            DispatchQueue.main.async {
                self?.updateUI(with: response)
            }
        }
        extensionViewModel?.onMessageReceived = { [weak self] message in
            DispatchQueue.main.async {
                self?.messageLabel?.text = "Message from App: \(message)"
            }
        }
    }
    
    private func processInputItems() {
        guard let extensionContext = extensionContext else { return }
        
        Logger.shared.log("🔌 Extension: Processing input items", level: .info)
        
        var imageFound = false
        for item in extensionContext.inputItems as! [NSExtensionItem] {
            for provider in item.attachments! {
                if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
                    // Handle URL
                    provider.loadItem(forTypeIdentifier: UTType.url.identifier) { [weak self] (url, error) in
                        if let url = url as? URL {
                            Logger.shared.log("🔌 Extension: Received URL: \(url.absoluteString)", level: .info)
                            DispatchQueue.main.async {
                                self?.statusLabel?.text = "URL: \(url.absoluteString)"
                            }
                        }
                    }
                } else if provider.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
                    // Handle image
                    weak var weakImageView = self.imageView
                    provider.loadItem(forTypeIdentifier: UTType.image.identifier) { (imageURL, error) in
                        if let imageURL = imageURL as? URL {
                            Task { @MainActor in
                                if let strongImageView = weakImageView {
                                    strongImageView.image = UIImage(data: try! Data(contentsOf: imageURL))
                                    Logger.shared.log("🔌 Extension: Image loaded", level: .success)
                                }
                            }
                        }
                    }
                    imageFound = true
                }
            }
            if imageFound { break }
        }
    }
    
    private func loadSharedData() {
        Logger.shared.log("🔌 Extension: Loading shared data from app", level: .info)
        
        // Load last message from app
        if let lastMessage = AppGroupManager.shared.getValue(forKey: "lastMessageFromApp") as? String {
            messageLabel?.text = "Last message from App: \(lastMessage)"
            Logger.shared.log("🔌 Extension: Loaded message: \(lastMessage)", level: .success)
        }
        
        // Load all messages
        do {
            if let messages = try AppGroupManager.shared.load([SharedMessage].self, key: "sharedMessages") {
                if let latestMessage = messages.first(where: { $0.sender == "App" }) {
                    messageLabel?.text = "Message from App: \(latestMessage.message)"
                }
            }
        } catch {
            Logger.shared.logError(error, context: "Loading shared messages in extension")
        }
    }
    
    @objc private func testNetworkTapped() {
        Logger.shared.log("🔌 Extension: Test network button tapped", level: .info)
        activityIndicator?.startAnimating()
        testButton?.isEnabled = false
        statusLabel?.text = "Testing network..."
        
        Task {
            await extensionViewModel?.testNetworkRequest()
            DispatchQueue.main.async {
                self.activityIndicator?.stopAnimating()
                self.testButton?.isEnabled = true
            }
        }
    }
    
    @objc private func sendMessageTapped() {
        Logger.shared.log("🔌 Extension: Send message button tapped", level: .info)
        extensionViewModel?.sendMessageToApp("Hello from Extension! Network test completed.")
        statusLabel?.text = "Message sent to app!"
        statusLabel?.textColor = .systemGreen
    }
    
    private func updateUI(with response: NetworkResponse) {
        statusLabel?.text = response.isSuccess ? "✅ Request Successful" : "❌ Request Failed"
        statusLabel?.textColor = response.isSuccess ? .systemGreen : .systemRed
        
        if let data = response.data, let string = String(data: data, encoding: .utf8) {
            responseTextView?.text = String(string.prefix(1000)) + (string.count > 1000 ? "\n... (truncated)" : "")
        } else if let error = response.error {
            responseTextView?.text = "Error: \(error.localizedDescription)"
        }
    }
    
    @IBAction func done() {
        Logger.shared.log("🔌 Extension: Done button tapped", level: .info)
        extensionContext?.completeRequest(returningItems: extensionContext?.inputItems, completionHandler: nil)
    }
}
