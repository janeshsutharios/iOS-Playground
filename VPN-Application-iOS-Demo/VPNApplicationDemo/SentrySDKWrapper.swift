//
//  SentrySDKWrapper.swift
//  DemoApplication
//

import Sentry

protocol SentrySDKWrapperProtocol {
    func addBreadcrumb(_ crumb: Breadcrumb)
    func capture(event: Sentry.Event)
    func trace(message: String)
}

class SentrySDKWrapper: SentrySDKWrapperProtocol {
    init(dsn: String) {
        SentrySDK.start { options in
            options.dsn = dsn
            options.tracesSampleRate = 1.0
            options.configureProfiling = {
                $0.sessionSampleRate = 1.0
                $0.lifecycle = .trace
            }
            options.enableLogs = true
        }
    }

    func addBreadcrumb(_ crumb: Breadcrumb) {
        SentrySDK.addBreadcrumb(crumb)
    }

    func capture(event: Sentry.Event) {
        SentrySDK.capture(event: event)
    }

    func trace(message: String) {
        SentrySDK.logger.trace(message)
    }
}
