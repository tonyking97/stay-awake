import Foundation
import Combine
import ServiceManagement
import WidgetKit

/// Single source of truth for UI-facing state, shared between the menu bar
/// item and the Settings window. External changes (from the Control Center
/// widget, via Darwin notification) flow in through `syncFromExternalChange()`
/// rather than the `toggle*` methods, so they don't re-post a notification
/// the app itself just received.
final class AppState: ObservableObject {
    static let shared = AppState()

    private static let showMenuBarIconKey = "showMenuBarIcon"

    @Published private(set) var isAwakeEnabled: Bool = AwakeState.isEnabled
    @Published private(set) var launchAtLogin: Bool = (SMAppService.mainApp.status == .enabled)
    @Published var showMenuBarIcon: Bool = (UserDefaults.standard.object(forKey: showMenuBarIconKey) as? Bool) ?? true {
        didSet {
            guard oldValue != showMenuBarIcon else { return }
            UserDefaults.standard.set(showMenuBarIcon, forKey: Self.showMenuBarIconKey)
        }
    }

    private init() {}

    func toggleAwake() {
        let newValue = !isAwakeEnabled
        AwakeState.setEnabled(newValue)
        PowerAssertionManager.shared.setActive(newValue)
        isAwakeEnabled = newValue
        // Control Center doesn't re-query the widget on its own when the
        // change originates outside it (e.g. the menu bar) — ask it to.
        ControlCenter.shared.reloadControls(ofKind: AwakeState.controlKind)
    }

    func syncFromExternalChange() {
        let active = AwakeState.isEnabled
        PowerAssertionManager.shared.setActive(active)
        isAwakeEnabled = active
    }

    func toggleLaunchAtLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            NSLog("StayAwake: failed to toggle launch-at-login: \(error)")
        }
        launchAtLogin = (SMAppService.mainApp.status == .enabled)
    }
}
