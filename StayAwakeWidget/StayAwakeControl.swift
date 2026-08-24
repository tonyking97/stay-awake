import WidgetKit
import SwiftUI
import AppIntents

struct StayAwakeControl: ControlWidget {
    static let kind = AwakeState.controlKind

    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: Self.kind, provider: Provider()) { isOn in
            ControlWidgetToggle(
                "Stay Awake",
                isOn: isOn,
                action: ToggleAwakeIntent()
            ) { isOn in
                Label(
                    isOn ? "Staying Awake" : "Stay Awake",
                    systemImage: isOn ? "cup.and.saucer.fill" : "moon.zzz.fill"
                )
            }
        }
        .displayName("Stay Awake")
        .description("Prevents your Mac from sleeping.")
    }

    struct Provider: ControlValueProvider {
        var previewValue: Bool { false }

        func currentValue() async throws -> Bool {
            AwakeState.isEnabled
        }
    }
}
