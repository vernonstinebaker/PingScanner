IOS_SIM ?= $(shell ./scripts/select-ios-sim.sh)

.PHONY: lint format check test test-swift test-mac test-ios test-ui dead-code

lint:
	swiftlint --strict
	swiftformat Sources Tests PingScanner PingScannerTests --lint

format:
	swiftformat Sources Tests PingScanner PingScannerTests

check:
	swift build
	xcodebuild build -project PingScanner.xcodeproj -scheme PingScanner -destination 'platform=macOS' -quiet
	xcodebuild build -project PingScanner.xcodeproj -scheme PingScanner -destination 'generic/platform=iOS Simulator' -quiet

test-swift:
	swift test

test-mac:
	xcodebuild test -project PingScanner.xcodeproj -scheme PingScanner -destination 'platform=macOS' -skip-testing:PingScannerUITests

test-ios:
	xcodebuild test -project PingScanner.xcodeproj -scheme PingScanner -destination 'platform=iOS Simulator,name=$(IOS_SIM)' -skip-testing:PingScannerUITests

test-ui:
	xcodebuild test -project PingScanner.xcodeproj -scheme PingScanner -destination 'platform=iOS Simulator,name=$(IOS_SIM)' -only-testing:PingScannerUITests

test: test-swift test-mac

dead-code:
	./scripts/periphery-isolated.sh
