import IOKit.pwr_mgt
import Foundation

/// Wraps IOKit's power-management assertion API. Holding a reference to
/// `kIOPMAssertionTypeNoIdleSleep` while the process stays alive is the
/// documented way to keep a Mac awake without shelling out to `caffeinate`.
final class PowerAssertionManager {
    static let shared = PowerAssertionManager()

    private var assertionID: IOPMAssertionID = 0
    private(set) var isActive = false

    func setActive(_ active: Bool) {
        guard active != isActive else { return }
        if active {
            let reason = "User enabled Stay Awake from Control Center" as CFString
            let result = IOPMAssertionCreateWithName(
                kIOPMAssertionTypeNoIdleSleep as CFString,
                IOPMAssertionLevel(kIOPMAssertionLevelOn),
                reason,
                &assertionID
            )
            isActive = (result == kIOReturnSuccess)
        } else {
            if assertionID != 0 {
                IOPMAssertionRelease(assertionID)
                assertionID = 0
            }
            isActive = false
        }
    }
}
