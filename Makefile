# Flutter Project Makefile
# Available commands: help, start, stop, restart, build

.PHONY: help start stop restart build clean install start-web start-android apk-info

# Default target - show help
help:
	@echo "Available commands:"
	@echo "  make help     - Show this help message"
	@echo "  make start    - Start the Flutter development server"
	@echo "  make stop     - Stop the Flutter development server"
	@echo "  make restart  - Restart the Flutter development server"
	@echo "  make build    - Build the Flutter project"
	@echo "  make clean    - Clean build artifacts"
	@echo "  make install  - Install Flutter dependencies"
	@echo "  make start-web - Start on web browser (fastest)"
	@echo "  make start-android - Start on Android emulator"
	@echo "  make apk-info - Show APK information and location"

# Start the Flutter development server
start:
	@echo "Starting Flutter development server..."
	@echo "Available options:"
	@echo "1. Web (fastest): flutter run -d chrome"
	@echo "2. Android emulator: flutter run -d android"
	@echo "3. Let Flutter choose: flutter run"
	@echo ""
	@echo "Starting with web (fastest option)..."
	@flutter run -d chrome

# Stop the Flutter development server (Ctrl+C equivalent)
stop:
	@echo "Stopping Flutter development server..."
	@pkill -f "flutter run" || true

# Restart the Flutter development server
restart: stop start

# Build the Flutter project
build:
	@echo "Building Flutter project..."
	@export JAVA_HOME=/opt/homebrew/opt/openjdk@17 && export PATH="/opt/homebrew/opt/openjdk@17/bin:$$PATH" && flutter build apk --release
	@echo "Renaming APK with version..."
	@VERSION=$$(grep '^version:' pubspec.yaml | sed 's/version: //' | sed 's/+.*//') && \
	BUILD_NUM=$$(grep '^version:' pubspec.yaml | sed 's/.*+//') && \
	cp build/app/outputs/flutter-apk/app-release.apk build/app/outputs/flutter-apk/corfa_v$$VERSION_build$$BUILD_NUM.apk && \
	echo "✅ APK created: corfa_v$$VERSION_build$$BUILD_NUM.apk"

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	@flutter clean

# Install Flutter dependencies
install:
	@echo "Installing Flutter dependencies..."
	@flutter pub get

# Start on web browser (fastest option)
start-web:
	@echo "Starting Flutter app on web browser..."
	@flutter run -d chrome

# Start on Android emulator
start-android:
	@echo "Starting Flutter app on Android emulator..."
	@export JAVA_HOME=/opt/homebrew/opt/openjdk@17 && export PATH="/opt/homebrew/opt/openjdk@17/bin:$$PATH" && flutter run -d emulator-5554 --android-skip-build-dependency-validation

# Show APK information
apk-info:
	@echo "📱 CorFA APK Information:"
	@echo "========================="
	@VERSION=$$(grep '^version:' pubspec.yaml | sed 's/version: //' | sed 's/+.*//') && \
	BUILD_NUM=$$(grep '^version:' pubspec.yaml | sed 's/.*+//') && \
	echo "Version: $$VERSION" && \
	echo "Build: $$BUILD_NUM" && \
	echo "APK Name: corfa_v$$VERSION_build$$BUILD_NUM.apk" && \
	echo "" && \
	echo "📁 APK Location:" && \
	echo "build/app/outputs/flutter-apk/" && \
	echo "" && \
	echo "📊 APK Files:" && \
	ls -lh build/app/outputs/flutter-apk/*.apk 2>/dev/null || echo "No APK files found. Run 'make build' first."
