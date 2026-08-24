import AppIntents

struct ToggleAwakeIntent: SetValueIntent {
    static var title: LocalizedStringResource = "Toggle Stay Awake"

    @Parameter(title: "Stay Awake")
    var value: Bool

    func perform() async throws -> some IntentResult {
        AwakeState.setEnabled(value)
        return .result()
    }
}
