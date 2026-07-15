#!/bin/bash
# Script to run Flutter app on Android physical device with automated port forwarding

echo "=========================================="
echo "🔄 Setting up ADB reverse port forwarding..."
echo "=========================================="
adb reverse tcp:3000 tcp:3000
adb reverse tcp:3001 tcp:3001
adb reverse tcp:3002 tcp:3002

echo "🚀 Starting Flutter..."
flutter run "$@"
