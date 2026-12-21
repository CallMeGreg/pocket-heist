LOCAL_GODOT := build/engine/Godot.app/Contents/MacOS/Godot
GODOT ?= $(if $(wildcard $(LOCAL_GODOT)),$(LOCAL_GODOT),godot)
ENGINE := "$(GODOT)" --headless --path .
.DEFAULT_GOAL := playtest

.PHONY: play playtest import test ios ios-production mac windows linux steam android android-production web

play: import
	"$(GODOT)" --path .

playtest: import
	"$(GODOT)" --path . --audio-driver Dummy

import:
	@$(ENGINE) --version | grep -q '^4\.8\.' || { echo 'Set GODOT to the Godot 4.8 executable.'; exit 1; }
	$(ENGINE) --import

test: import
	$(ENGINE) --quit-after 300 --script res://tests/heist_test.gd

ios: import
	mkdir -p build/ios/playtest
	$(ENGINE) --export-release "iOS Playtest"
	python3 tools/prepare_ios.py playtest

ios-production: import
	mkdir -p build/ios/production
	$(ENGINE) --export-release "iOS Production"
	python3 tools/prepare_ios.py production

steam: windows linux mac

windows: import
	mkdir -p build/windows
	$(ENGINE) --export-release Windows

linux: import
	mkdir -p build/linux
	$(ENGINE) --export-release Linux

mac: import
	mkdir -p build/mac
	$(ENGINE) --export-release macOS

android: import
	mkdir -p build/android
	$(ENGINE) --export-debug "Android Playtest"

android-production: import
	mkdir -p build/android
	$(ENGINE) --export-release "Android Production"

web: import
	mkdir -p build/web
	$(ENGINE) --export-release "Web Preview"
