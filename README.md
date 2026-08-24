# StayAwake

A small macOS utility that keeps your Mac awake, controllable from a Control
Center toggle (macOS 26 Tahoe and later) as well as a menu bar item.

<p>
  <img src="docs/settings.png" alt="StayAwake Settings window" width="320">
  <img src="docs/menubar-icon.png" alt="StayAwake menu bar icon" width="40">
</p>

## Features

- Control Center toggle to prevent your Mac from sleeping, using the
  third-party Control Center widget support introduced in macOS 26.
- Menu bar item with a quick toggle and a Settings window.
- Settings window: keep-awake toggle, launch at login, and an option to hide
  the menu bar icon (Control Center remains functional either way).
- Uses IOKit's `IOPMAssertionCreateWithName` with
  `kIOPMAssertionTypeNoIdleSleep` to prevent sleep, the same mechanism
  `caffeinate` uses, instead of shelling out to a subprocess.

## Requirements

- macOS 26 (Tahoe) or later. The Control Center widget API this app relies
  on does not exist on earlier versions of macOS.
- To build: Xcode 26 or later, and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

## Building

```
brew install xcodegen
xcodegen generate
xcodebuild -project StayAwake.xcodeproj -scheme StayAwakeApp -configuration Release -allowProvisioningUpdates build
```

The build produces `StayAwakeApp.app`, containing the main app and the
`StayAwakeWidget` Control Center extension. Copy it to `/Applications` to
install it, for example:

```
cp -R "$(xcodebuild -project StayAwake.xcodeproj -scheme StayAwakeApp -configuration Release -showBuildSettings | awk -F' = ' '/ BUILT_PRODUCTS_DIR /{print $2; exit}')/StayAwakeApp.app" /Applications/
```

## Installing a downloaded build

Rather than building it yourself, you can download the latest build from the
[Releases page](https://github.com/tonyking97/stay-awake/releases/latest):
download `StayAwake.zip` from the most recent release, then follow these
steps.

1. Unzip it and move `StayAwakeApp.app` to `/Applications`.
2. The first launch will be blocked by Gatekeeper, since this app is not
   signed with a paid Apple Developer account or notarized. Right-click the
   app and choose Open, then confirm Open again in the dialog. Alternatively,
   go to System Settings, Privacy and Security, and choose Open Anyway next
   to the StayAwakeApp warning.
3. Open the app once so it registers itself and its Control Center
   extension with the system.
4. Add the Control Center toggle: open Control Center, edit or customize
   controls, find Stay Awake, and add it, the same way you would add any
   other Control Center module.
5. Open Settings from the menu bar icon to configure launch at login or to
   hide the menu bar icon.

## Architecture

The Control Center widget extension process is not guaranteed to stay
alive, so it cannot safely hold the sleep assertion itself. Instead, the
main app runs persistently as a background agent (an `LSUIElement` app,
optionally registered to launch at login via `SMAppService`) and holds the
actual `IOPMAssertion`.

The widget's toggle action only flips a value in a shared preferences
domain and sends a Darwin notification. The main app listens for that
notification, reads the new value, and creates or releases the real power
assertion to match. The menu bar item and the Settings window share the
same state through an in-process `AppState` object, and ask WidgetKit to
reload the Control Center tile whenever they change the state locally, so
Control Center and the menu bar stay in sync regardless of which one a
change originated from.

## Why not App Groups

App Groups are the usual way to share state between an app and its
extension, but the App Groups capability cannot be granted to a free
(Personal Team) Apple Developer account, only to a paid Apple Developer
Program account. This project instead uses the
`com.apple.security.temporary-exception.shared-preference.read-write`
sandbox entitlement, a raw sandbox exception rather than a portal-managed
capability, to let the app and the widget extension read and write one
named preferences domain directly. This works on a free account and
requires no paid enrollment.

## License

MIT. See [LICENSE](LICENSE).
