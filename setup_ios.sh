#!/bin/bash

echo "Setting up iOS development environment..."

# Check if Xcode is installed
if [ ! -d "/Applications/Xcode.app" ]; then
    echo "❌ Xcode is not installed. Please install it from the App Store first."
    exit 1
fi

echo "✓ Xcode found"

# Switch to Xcode developer directory
echo "Configuring Xcode command line tools..."
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer

# Accept license
echo "Accepting Xcode license..."
sudo xcodebuild -license accept

# Run first launch setup
echo "Running Xcode first launch setup..."
sudo xcodebuild -runFirstLaunch

# Install CocoaPods
echo "Installing CocoaPods..."
if ! command -v pod &> /dev/null; then
    sudo gem install cocoapods
else
    echo "✓ CocoaPods already installed"
fi

# Install iOS simulator components
echo "Installing iOS simulator components..."
xcodebuild -downloadPlatform iOS

echo ""
echo "✅ iOS setup complete!"
echo ""
echo "Next steps:"
echo "1. Open Xcode and install additional components if prompted"
echo "2. List available simulators: flutter emulators"
echo "3. Launch a simulator: open -a Simulator"
echo "4. Run your app: flutter run -d ios"

