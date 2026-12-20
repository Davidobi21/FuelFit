import Foundation
import Sentry
import os

enum DiagnosticsService {
    private static let logger = Logger(subsystem: "com.davidobi.fuelfit", category: "FuelFit")
    private static let enabledKey = "diagnosticsEnabled"

    static var isEnabled: Bool {
        get { UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: enabledKey) }
    }

    static func configure() {
        guard isEnabled, let configuration = try? AppConfiguration(), let dsn = configuration.sentryDSN else {
            return
        }
        SentrySDK.start { options in
            options.dsn = dsn
            options.tracesSampleRate = 0.10
        }
    }

    static func capture(_ error: Error, context: String) {
        logger.error("\(context, privacy: .public): \(error.localizedDescription, privacy: .public)")
        guard isEnabled else { return }
        SentrySDK.configureScope { scope in
            scope.setContext(value: ["context": context], key: "FuelFit")
        }
        SentrySDK.capture(error: error)
    }

    static func breadcrumb(_ message: String) {
        logger.info("\(message, privacy: .public)")
        guard isEnabled else { return }
        let crumb = Breadcrumb()
        crumb.level = .info
        crumb.category = "FuelFit"
        crumb.message = message
        SentrySDK.addBreadcrumb(crumb)
    }
}
