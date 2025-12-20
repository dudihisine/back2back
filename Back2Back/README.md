# Back2Back

A macOS menu bar app that automatically converts text typed in the wrong keyboard layout to the correct one.

## Features

- **Universal Layout Support**: Works with ANY keyboard layouts you have configured on your Mac (Hebrew, Russian, Arabic, Greek, etc.)
- **Physical Key Mapping**: Converts text based on physical key positions, not character values
- **Global Keyboard Shortcut**: Press `⌘⇧L` (Command + Shift + L) to convert selected text instantly
- **Menu Bar Integration**: Lives in your menu bar for easy access
- **Lightweight**: Runs in the background with minimal resource usage

## How It Works

1. Select text that was typed in the wrong keyboard layout
2. Press `⌘⇧L` (Command + Shift + L)
3. The app converts the text by mapping each character to its corresponding key position in your other keyboard layout
4. The converted text replaces your selection automatically

## Example

If you have English and Hebrew layouts:
- You type `akuo` while on English layout
- You meant to type `שלום` (which are the same physical keys on Hebrew layout)
- Select the text and press `⌘⇧L`
- The text is instantly converted to `שלום`

Works with any layout combination: English ↔ Russian, English ↔ Arabic, French ↔ Hebrew, etc.

## Tech Stack

- **Language**: Swift
- **Framework**: SwiftUI
- **Platform**: macOS 13.0+
- **Architecture**: Native macOS menu bar application
- **Key Technologies**:
  - Accessibility APIs for text manipulation
  - Carbon HotKey API for global keyboard shortcuts
  - Text Input Sources API for layout detection
  - NSStatusBar for menu bar integration

## Installation

### Requirements

- macOS 13.0 or later
- Xcode 14.0 or later (for building from source)
- Multiple keyboard layouts configured in System Settings

### Building from Source

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd Back2Back
   ```

2. **Open in Xcode**:
   ```bash
   open Back2Back.xcodeproj
   ```

3. **Build and run**:
   - Select your target in Xcode
   - Press `⌘B` to build
   - Press `⌘R` to run

### First Run Setup

When you first run Back2Back, you'll need to grant it two permissions:

1. **Accessibility Permission**: Required to read and replace selected text
   - System Settings → Privacy & Security → Accessibility
   - Enable "Back2Back"

2. **Input Monitoring** (if prompted): Required to capture the keyboard shortcut
   - System Settings → Privacy & Security → Input Monitoring
   - Enable "Back2Back"

## Usage

### Basic Usage

1. Launch Back2Back (it will appear in your menu bar)
2. Configure multiple keyboard layouts in System Settings if you haven't already
3. Type text in the wrong layout
4. Select the text you want to convert
5. Press `⌘⇧L` to convert it to the correct layout

### Advanced Features

- **Layout Detection**: The app automatically detects which layout your selected text was typed in
- **Bi-directional Conversion**: Works in both directions between any configured layouts
- **Preserve Formatting**: Spaces, punctuation, and capitalization are maintained

## Project Structure

```
Back2Back/
├── Back2Back/
│   ├── Back2BackApp.swift          # Main app entry point and SwiftUI app lifecycle
│   ├── ContentView.swift           # Primary user interface (menu bar integration)
│   ├── LayoutConverter.swift       # Core keyboard layout conversion logic
│   ├── KeyboardShortcutManager.swift # Global keyboard shortcut handling
│   ├── AccessibilityManager.swift  # Text selection and replacement via Accessibility APIs
│   ├── Back2Back.entitlements     # App permissions and entitlements
│   └── Info.plist                 # App configuration and metadata
└── Back2Back.xcodeproj/           # Xcode project configuration
```

## Key Components

### Core Classes

- **Back2BackApp.swift**: Main application entry point using SwiftUI App protocol
- **ContentView.swift**: Menu bar interface and app controls
- **LayoutConverter.swift**: Handles the physical key mapping between different keyboard layouts
- **KeyboardShortcutManager.swift**: Manages global keyboard shortcut registration and handling
- **AccessibilityManager.swift**: Interfaces with macOS Accessibility APIs to read and modify selected text

### How Layout Conversion Works

1. **Text Selection**: AccessibilityManager captures currently selected text
2. **Layout Detection**: LayoutConverter analyzes the text to determine source layout
3. **Key Mapping**: Each character is mapped to its physical key position
4. **Conversion**: Physical keys are mapped to target layout characters
5. **Replacement**: AccessibilityManager replaces the selection with converted text

## Usage Tips

- Make sure you have at least 2 keyboard layouts enabled in System Settings → Keyboard → Input Sources
- The app works best with text that uses letters (a-z, and their layout equivalents)
- Punctuation and spaces are preserved during conversion
- The app automatically detects which layout your text was typed in

## Troubleshooting

### "No Text Selected" notification
- Make sure you've selected the text before pressing the shortcut
- Try using the mouse to select text instead of keyboard selection

### "Conversion Failed" notification
- Ensure you have multiple keyboard layouts configured
- Make sure the selected text contains characters from one of your layouts
- Some special characters may not convert properly

### Shortcut not working
- Check that Back2Back has Accessibility and Input Monitoring permissions
- Try restarting the app
- Make sure no other app is using the same shortcut

## Development

### Running Tests

```bash
# Run unit tests
xcodebuild test -project Back2Back.xcodeproj -scheme Back2Back
```

### Debugging

1. Enable debug logging in Xcode console
2. Check Console.app for Back2Back logs
3. Test with different layout combinations

### Building for Distribution

1. Archive the project in Xcode (`Product → Archive`)
2. Export for distribution
3. Sign with Developer ID for distribution outside App Store
4. Notarize with Apple if distributing outside App Store

## Keyboard Shortcut

The default shortcut is `⌘⇧L` (Command + Shift + L). This was chosen because:
- It's easy to remember (L for "Layout")
- It's not commonly used by other applications
- It's accessible with one hand on most keyboards

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Test thoroughly on different layout combinations
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

## License

[Add your license information here]

## Support

For questions, bug reports, or feature requests, please [add contact information or issue tracker link].

## Acknowledgments

- Built with SwiftUI and native macOS APIs
- Inspired by the need for seamless multilingual typing
- Thanks to the open source community for layout mapping resources