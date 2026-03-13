## iOS Pomodoro app build Makefile
## Adjust PROJECT and SCHEME to match your Xcode project.

PROJECT ?= PomodoroApp
SCHEME ?= PomodoroApp
CONFIGURATION ?= Release

ARCHIVE_PATH ?= build/$(SCHEME).xcarchive
EXPORT_PATH ?= build/export
EXPORT_OPTIONS_PLIST ?= ExportOptions.plist

.PHONY: build clean

## make build
## - Archives the app for iOS devices
## - Exports an .ipa into build/export/
build: clean
	xcodebuild \
		-project $(PROJECT).xcodeproj \
		-scheme $(SCHEME) \
		-configuration $(CONFIGURATION) \
		-destination 'generic/platform=iOS' \
		-archivePath $(ARCHIVE_PATH) \
		clean archive
	xcodebuild \
		-exportArchive \
		-archivePath $(ARCHIVE_PATH) \
		-exportPath $(EXPORT_PATH) \
		-exportOptionsPlist $(EXPORT_OPTIONS_PLIST)

clean:
	rm -rf build
