import SwiftUI

struct SettingsView: View {
    @ObservedObject var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("StayAwake")
                .font(.title2)
                .bold()

            Toggle("Keep Mac Awake", isOn: Binding(
                get: { appState.isAwakeEnabled },
                set: { _ in appState.toggleAwake() }
            ))

            Toggle("Launch at Login", isOn: Binding(
                get: { appState.launchAtLogin },
                set: { _ in appState.toggleLaunchAtLogin() }
            ))

            Toggle("Show Menu Bar Icon", isOn: $appState.showMenuBarIcon)

            if !appState.showMenuBarIcon {
                Text("Reopen StayAwake from Applications or Spotlight to get back to this window.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Divider()

            HStack {
                Spacer()
                Button("Quit StayAwake") {
                    NSApp.terminate(nil)
                }
            }
        }
        .padding(20)
        .frame(width: 320)
    }
}
