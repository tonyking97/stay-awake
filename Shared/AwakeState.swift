import Foundation

enum AwakeState {
    /// Shared preferences domain granted via the
    /// `com.apple.security.temporary-exception.shared-preference.read-write`
    /// sandbox entitlement. App Groups require a paid Apple Developer Program
    /// account; this raw sandbox exception achieves the same cross-process
    /// preference sharing on a free Personal Team.
    static let sharedDomain = "com.tonyking.stayawake.shared"
    static let toggleNotificationName = "com.tonyking.stayawake.toggleChanged" as CFString
    /// Identifier of the Control Center control, shared so the main app can
    /// ask WidgetKit to reload it after a state change it originated (e.g.
    /// from the menu bar), since Control Center doesn't otherwise re-query
    /// the extension on an external Darwin notification.
    static let controlKind = "com.tonyking.stayawake.app.control"
    private static let key = "isAwakeEnabled"

    private static var defaults: UserDefaults {
        UserDefaults(suiteName: sharedDomain) ?? .standard
    }

    static var isEnabled: Bool {
        get { defaults.bool(forKey: key) }
        set { defaults.set(newValue, forKey: key) }
    }

    /// Notifies the main app (running as a background agent) that the
    /// desired state changed, so it can create/release the sleep assertion.
    /// Darwin notifications cross the app <-> extension process boundary
    /// without needing the receiver to already be listening via XPC.
    static func postToggleNotification() {
        CFNotificationCenterPostNotification(
            CFNotificationCenterGetDarwinNotifyCenter(),
            CFNotificationName(toggleNotificationName),
            nil, nil, true
        )
    }

    static func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
        postToggleNotification()
    }
}
