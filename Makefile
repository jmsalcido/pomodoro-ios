## iOS Pomodoro app — one command to run on simulator
## Usage: make run

PROJECT ?= PomodoroApp
SCHEME ?= PomodoroApp
CONFIGURATION ?= Debug

.PHONY: run build check-env clean

# Default target to run on simulator
run: check-env clean
	@echo "Building for iOS Simulator..."
	@DEST=$$(xcrun simctl list devices available | grep -E 'iPhone.*\(' | head -1 | sed -n 's/.*(\([A-F0-9-]*\)).*/\1/p'); \
	if [ -z "$$DEST" ]; then \
		echo ""; echo "*** ERROR: No iOS simulator found. In Xcode: Window → Devices and Simulators → Simulators → + ***"; exit 1; \
	fi; \
	xcodebuild \
		-project $(PROJECT).xcodeproj \
		-scheme $(SCHEME) \
		-configuration $(CONFIGURATION) \
		-destination 'id='$$DEST \
		-derivedDataPath build/DerivedData \
		-quiet \
		clean build || { echo ""; echo "*** Build failed. Check scheme '$(SCHEME)' and that a simulator is installed. ***"; exit 1; }
	@echo "Launching on simulator..."
	@$(MAKE) --no-print-directory boot-and-run

boot-and-run:
	@SIM_BOOTED=$$(xcrun simctl list devices available | grep -E 'iPhone.*\(Booted\)' | head -1); \
	if [ -n "$$SIM_BOOTED" ]; then \
		UDID=$$(echo "$$SIM_BOOTED" | sed -n 's/.*(\([A-F0-9-]*\)) (Booted).*/\1/p'); \
		echo "Using already booted simulator: $$UDID"; \
	else \
		UDID=$$(xcrun simctl list devices available | grep -E 'iPhone.*\(' | head -1 | sed -n 's/.*(\([A-F0-9-]*\)).*/\1/p'); \
		if [ -z "$$UDID" ]; then \
			echo ""; echo "*** ERROR: No iOS simulator device found. Xcode → Window → Devices and Simulators → Simulators → + ***"; exit 1; \
		fi; \
		echo "Booting simulator $$UDID..."; \
		xcrun simctl boot "$$UDID" 2>/dev/null || true; \
		open -a Simulator 2>/dev/null || echo "*** Open Simulator manually (Simulator.app). ***"; \
		sleep 3; \
	fi; \
	APP=$$(find build/DerivedData -name "*.app" -path "*Build/Products*" | head -1); \
	if [ -z "$$APP" ]; then echo ""; echo "*** ERROR: Built .app not found under build/DerivedData ***"; exit 1; fi; \
	xcrun simctl install "$$UDID" "$$APP"; \
	BUNDLE=$$(defaults read "$$APP/Info.plist" CFBundleIdentifier 2>/dev/null); \
	xcrun simctl launch "$$UDID" "$$BUNDLE"

check-env:
	@echo "Checking environment..."
	@command -v xcodebuild >/dev/null 2>&1 || { \
		echo ""; \
		echo "*** Xcode / Command Line Tools not found ***"; \
		echo "  - Install Xcode from the App Store, then run: sudo xcode-select -s /Applications/Xcode.app/Contents/Developer"; \
		echo "  - Or install only CLI tools: xcode-select --install"; \
		echo ""; exit 1; }
	@xcode-select -p >/dev/null 2>&1 || { \
		echo ""; \
		echo "*** Xcode developer path not set ***"; \
		echo "  Run: sudo xcode-select -s /Applications/Xcode.app/Contents/Developer"; \
		echo ""; exit 1; }
	@xcrun simctl list devices >/dev/null 2>&1 || { \
		echo ""; \
		echo "*** Simulator not available ***"; \
		echo "  Install Xcode and add an iOS Simulator runtime: Xcode → Window → Devices and Simulators → Simulators → +"; \
		echo ""; exit 1; }
	@[ -d "$(PROJECT).xcodeproj" ] || { \
		echo ""; \
		echo "*** Project not found: $(PROJECT).xcodeproj ***"; \
		echo "  Run this Makefile from the project root (where $(PROJECT).xcodeproj lives)."; \
		echo ""; exit 1; }
	@echo "Environment OK."

clean:
	@rm -rf build
	@echo "Cleaned build/"

# Backwards-compatible alias for older instructions
build: run
