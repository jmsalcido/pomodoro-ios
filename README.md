## Simple Pomodoro iOS app

This folder contains helper files to build your iOS Pomodoro app from the command line.

### 1. Create the Xcode project

1. Open Xcode → `File` → `New` → `Project…`
2. Choose **iOS → App (SwiftUI)**.
3. Name it something like **PomodoroApp**.
4. Save the project **into this folder** (same directory as this `README.md` and `Makefile`).
5. Replace the default SwiftUI files with the `PomodoroApp.swift` and `ContentView.swift` code from chat.

Make sure:
- The project file is named `PomodoroApp.xcodeproj` (or update the `PROJECT` variable in the `Makefile` if you choose a different name).
- The main scheme is also called `PomodoroApp` (or update `SCHEME` in the `Makefile`).

### 2. Build with `make`

From this directory in Terminal:

```bash
make build
```

This will:
- Run `xcodebuild` to create an archive at `build/PomodoroApp.xcarchive`.
- Export an `.ipa` and related files into `build/export/` using `ExportOptions.plist`.

### 3. Send to friends for testing

The typical flow is:

1. Open **Xcode → Window → Organizer → Archives**.
2. Select the archive produced by `make build` (or create an archive directly from Xcode).
3. Click **Distribute App** → **App Store Connect** → **Upload** (for TestFlight).
4. In App Store Connect, add your friends as **internal** or **external** testers so they can install the app via **TestFlight**.

> Note: You need an Apple Developer account and to set your app’s bundle ID, signing, and team in Xcode for this to work.

