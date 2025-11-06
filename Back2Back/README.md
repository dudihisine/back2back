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

## Installation

### Building from Source

1. Open `Back2Back.xcodeproj` in Xcode
2. Build the project (`⌘B`)
3. Run the app (`⌘R`)

### First Run Setup

When you first run Back2Back, you'll need to grant it two permissions:

1. **Accessibility Permission**: Required to read and replace selected text
   - System Settings → Privacy & Security → Accessibility
   - Enable "Back2Back"

2. **Input Monitoring** (if prompted): Required to capture the keyboard shortcut
   - System Settings → Privacy & Security → Input Monitoring
   - Enable "Back2Back"

## Requirements

- macOS 13.0 or later
- Multiple keyboard layouts configured in System Settings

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

## Keyboard Shortcut

The default shortcut is `⌘⇧L` (Command + Shift + L). This was chosen because:
- It's easy to remember (L for "Layout")
- It's not commonly used by other applications
- It's comfortable to press with one hand

## Privacy

Back2Back:
- Only reads text when you activate the keyboard shortcut
- Does not store or transmit any text
- Runs entirely locally on your Mac
- Does not require internet connection

## License

MIT License - Feel free to modify and distribute

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## Technical Details

The app uses:
- Swift and SwiftUI for the interface
- Carbon framework for keyboard layout detection
- Accessibility API for text selection and replacement
- Core Graphics events for keyboard shortcuts

The conversion works by:
1. Detecting all enabled keyboard layouts via `TISInputSource`
2. Building character maps for each layout based on physical key positions
3. Creating reverse lookups to find which key produces each character
4. Mapping characters from source layout → key position → target layout
