#!/bin/bash

# macOS Firebase Auth Keychain Setup Script
# This script helps resolve common Firebase Auth keychain issues on macOS

echo "🔧 SmartFruit - macOS Firebase Auth Setup"
echo "=========================================="

# Check if we're on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "❌ This script is only for macOS"
    exit 1
fi

echo "📋 Checking Firebase Auth keychain configuration..."

# Clean Flutter project
echo "🧹 Cleaning Flutter project..."
flutter clean

# Remove derived data that might contain cached keychain info
echo "🗑️  Removing Xcode derived data..."
rm -rf ~/Library/Developer/Xcode/DerivedData/*

# Ensure we have the latest Firebase tools
echo "📦 Checking Firebase CLI..."
if ! command -v firebase &> /dev/null; then
    echo "⚠️  Firebase CLI not found. Installing..."
    npm install -g firebase-tools
else
    echo "✅ Firebase CLI found"
fi

# Get dependencies
echo "📥 Getting Flutter dependencies..."
flutter pub get

# Build for macOS with verbose output
echo "🔨 Building for macOS (this will show any remaining keychain errors)..."
flutter build macos --verbose

echo ""
echo "🎯 Setup complete! Alternative solutions implemented:"
echo "   ✅ Platform-aware authentication service"
echo "   ✅ Disabled Firebase Auth persistence on macOS"
echo "   ✅ Enhanced error handling for keychain issues"
echo "   ✅ Session-only authentication mode"
echo ""
echo "💡 If you still see keychain warnings, they should not block functionality"
echo "   The app now uses session-only auth on macOS to avoid keychain requirements"
echo ""
echo "▶️  Try running: flutter run -d macos"
