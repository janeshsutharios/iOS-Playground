//
//  ViewController.swift
//  DemoApplication
//
//  Created by Janesh Suthar on 08/04/26.
//

import UIKit
import Sentry
import NetworkExtension

class ViewController: UIViewController {
    
    private var vpnManager: NETunnelProviderManager?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupButtons()
        observeVPNStatus()
    }
    
    private func observeVPNStatus() {
        NotificationCenter.default.addObserver(
            forName: .NEVPNStatusDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            let status = self?.vpnManager?.connection.status ?? .invalid
            let statusName: String
            switch status {
            case .invalid:      statusName = "invalid"
            case .disconnected: statusName = "disconnected"
            case .connecting:   statusName = "connecting"
            case .connected:    statusName = "connected"
            case .reasserting:  statusName = "reasserting"
            case .disconnecting: statusName = "disconnecting"
            @unknown default:   statusName = "unknown"
            }
           //  SentrySDK.logger.trace("VPN status changed: \(statusName)")
            print("[VPN] status → \(statusName)")
        }
    }
    
    private func setupButtons() {
        let stackView = UIStackView(arrangedSubviews: [
            makeButton(title: "Crash To Main App", color: .systemRed,    action: #selector(crashTapped)),
            makeButton(title: "Log Track",          color: .systemBlue,   action: #selector(logTrackTapped)),
            makeButton(title: "Crash Extension",    color: .systemRed, action: #selector(crashExtensionTapped)),
            makeButton(title: "Start VPN",          color: .systemGreen,  action: #selector(startVPNTapped)),
            makeButton(title: "Stop VPN",           color: .systemGray,   action: #selector(stopVPNTapped))
        ])
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.widthAnchor.constraint(equalToConstant: 200)
        ])
    }
    
    private func makeButton(title: String, color: UIColor, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.backgroundColor = color
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 10
        button.heightAnchor.constraint(equalToConstant: 50).isActive = true
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }
    
    @objc private func crashTapped() {
        let array: [String] = []
        _ = array.first!
    }
    
    @objc private func logTrackTapped() {
        SentrySDK.logger.trace("Janesh is sending a test trace log")
    }
    
    @objc private func startVPNTapped() {
        NETunnelProviderManager.loadAllFromPreferences { [weak self] managers, error in
            if let error = error {
                print("[VPN] loadAllFromPreferences error: \(error)")
                return
            }
            
            // Always reconfigure to ensure correct providerBundleIdentifier
            let manager = managers?.first ?? NETunnelProviderManager()
            let proto = NETunnelProviderProtocol()
            proto.providerBundleIdentifier = "com.janesh.DemoApplication.PacketTunnelPr"
            proto.serverAddress = "Demo"
            proto.providerConfiguration = [:]
            manager.protocolConfiguration = proto
            manager.localizedDescription = "DemoVPN"
            manager.isEnabled = true
            
            manager.saveToPreferences { error in
                if let error = error {
                    print("[VPN] saveToPreferences error: \(error)")
                    return
                }
                manager.loadFromPreferences { error in
                    if let error = error {
                        print("[VPN] loadFromPreferences error: \(error)")
                        return
                    }
                    self?.vpnManager = manager
                    self?.startTunnel(manager: manager)
                }
            }
        }
    }
    
    private func startTunnel(manager: NETunnelProviderManager) {
        do {
            try manager.connection.startVPNTunnel()
            print("[VPN] startVPNTunnel called")
        } catch {
            print("[VPN] startVPNTunnel error: \(error)")
        }
    }
    
    @objc private func stopVPNTapped() {
        vpnManager?.connection.stopVPNTunnel()
    }
    
    @objc private func crashExtensionTapped() {
        CFNotificationCenterPostNotification(
            CFNotificationCenterGetDarwinNotifyCenter(),
            CFNotificationName("com.janesh.DemoApplication.crashExtension" as CFString),
            nil, nil, true
        )
    }
}

