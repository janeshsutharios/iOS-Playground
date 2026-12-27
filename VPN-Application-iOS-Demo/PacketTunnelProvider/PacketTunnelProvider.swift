//
//  PacketTunnelProvider.swift
//  PacketTunnelProvider
//
//  Created by Janesh Suthar on 14/04/26.
//

import NetworkExtension
import Sentry

class PacketTunnelProvider: NEPacketTunnelProvider {

    override func startTunnel(options: [String : NSObject]? = nil) async throws {
        SentrySDK.start { options in
            options.dsn = "https://I-Have-Added-WorkingDSN-here.com"
            options.tracesSampleRate = 1.0
            options.enableLogs = true
        }
        SentrySDK.logger.trace("Tunnel starting")
        registerCrashNotification()

        let settings = NEPacketTunnelNetworkSettings(tunnelRemoteAddress: "127.0.0.1")
        settings.ipv4Settings = NEIPv4Settings(
            addresses: ["10.8.0.1"],
            subnetMasks: ["255.255.255.0"]
        )
        settings.dnsSettings = NEDNSSettings(servers: ["8.8.8.8", "8.8.4.4"])

        try await setTunnelNetworkSettings(settings)
        SentrySDK.logger.trace("Tunnel started successfully")
        startPacketLoop()
    }

    private func startPacketLoop() {
        packetFlow.readPacketObjects { [weak self] packets in
            // Demo: discard packets but keep the loop alive so the tunnel stays connected
            SentrySDK.logger.trace("Packets received: \(packets.count)")
            self?.startPacketLoop()
        }
    }

    private func registerCrashNotification() {
        CFNotificationCenterAddObserver(
            CFNotificationCenterGetDarwinNotifyCenter(),
            nil,
            { _, _, _, _, _ in
                SentrySDK.logger.trace("Crash triggered from main app")
                let array: [String] = []
                _ = array.first!
            },
            "com.janesh.DemoApplication.crashExtension" as CFString,
            nil,
            .deliverImmediately
        )
    }

    override func stopTunnel(with reason: NEProviderStopReason, completionHandler: @escaping () -> Void) {
        SentrySDK.logger.trace("Tunnel stopping, reason: \(reason.rawValue)")
        SentrySDK.flush(timeout: 2.0)
        completionHandler()
    }

    override func handleAppMessage(_ messageData: Data, completionHandler: ((Data?) -> Void)?) {
        SentrySDK.logger.trace("Received app message, length: \(messageData.count) bytes")
        completionHandler?(messageData)
    }

    override func sleep(completionHandler: @escaping () -> Void) {
        SentrySDK.logger.trace("Tunnel sleeping")
        SentrySDK.flush(timeout: 2.0)
        completionHandler()
    }

    override func wake() {
        SentrySDK.logger.trace("Tunnel woke up")
    }
}
