import Cocoa
import Carbon

class LayoutConverter {
    private var layouts: [TISInputSource] = []
    private var keyToCharMaps: [[Int: String]] = []
    
    init() {
        loadKeyboardLayouts()
        buildCharacterMaps()
    }
    
    // Load all enabled keyboard layouts from the system
    private func loadKeyboardLayouts() {
        let inputSourceNSArray = TISCreateInputSourceList(nil, false).takeRetainedValue() as NSArray
        let inputSourceList = inputSourceNSArray as! [TISInputSource]
        
        layouts = inputSourceList.filter { source in
            let category = TISGetInputSourceProperty(source, kTISPropertyInputSourceCategory)
            let categoryString = Unmanaged<CFString>.fromOpaque(category!).takeUnretainedValue() as String
            
            // Get keyboard layout sources
            if categoryString == (kTISCategoryKeyboardInputSource as String) {
                let isSelectable = TISGetInputSourceProperty(source, kTISPropertyInputSourceIsSelectCapable)
                if isSelectable != nil {
                    let isSelectableValue = Unmanaged<CFBoolean>.fromOpaque(isSelectable!).takeUnretainedValue()
                    return CFBooleanGetValue(isSelectableValue)
                }
            }
            return false
        }
        
        print("Found \(layouts.count) keyboard layouts")
        for layout in layouts {
            if let name = getLayoutName(layout) {
                print("  - \(name)")
            }
        }
    }
    
    private func getLayoutName(_ source: TISInputSource) -> String? {
        let nameProperty = TISGetInputSourceProperty(source, kTISPropertyLocalizedName)
        if nameProperty != nil {
            return Unmanaged<CFString>.fromOpaque(nameProperty!).takeUnretainedValue() as String
        }
        return nil
    }
    
    // Build character maps for each layout based on physical key positions
    private func buildCharacterMaps() {
        keyToCharMaps = []
        
        for layout in layouts {
            var charMap: [Int: String] = [:]
            
            // Get the keyboard layout data
            guard let layoutDataRef = TISGetInputSourceProperty(layout, kTISPropertyUnicodeKeyLayoutData) else {
                keyToCharMaps.append(charMap)
                continue
            }
            
            let layoutData = Unmanaged<CFData>.fromOpaque(layoutDataRef).takeUnretainedValue() as Data
            
            // Map common keycodes to characters
            let keyCodesToMap: [Int] = [
                0, 1, 2, 3, 4, 5, 6, 7, 8, 9,           // Q-P row: Q, W, E, R, T, Y, U, I, O, P
                11, 12, 13, 14, 15, 16, 17, 18, 19, 20, // A-L row: Q, W, E, R, T, Y, U, I, O, P (recheck)
                21, 22, 23, 24, 25, 26, 27, 28, 29,     // Main keys
                30, 31, 32, 33, 34, 35, 36, 37, 38, 39, // More keys
                40, 41, 42, 43, 44, 45, 46, 47, 48, 49, // Additional keys
                50                                       // More keys
            ]
            
            layoutData.withUnsafeBytes { (bytes: UnsafeRawBufferPointer) in
                let keyboardLayout = bytes.baseAddress?.assumingMemoryBound(to: UCKeyboardLayout.self)
                
                for keyCode in keyCodesToMap {
                    var deadKeyState: UInt32 = 0
                    var chars = [UniChar](repeating: 0, count: 4)
                    var length = 0
                    
                    let result = UCKeyTranslate(
                        keyboardLayout,
                        UInt16(keyCode),
                        UInt16(kUCKeyActionDisplay),
                        0,  // no modifiers
                        UInt32(LMGetKbdType()),
                        UInt32(kUCKeyTranslateNoDeadKeysMask),
                        &deadKeyState,
                        4,
                        &length,
                        &chars
                    )
                    
                    if result == noErr && length > 0 {
                        let character = String(utf16CodeUnits: chars, count: length)
                        charMap[keyCode] = character
                    }
                }
            }
            
            keyToCharMaps.append(charMap)
        }
    }
    
    // Convert text from one layout to another
    func convertText(_ text: String) -> String? {
        guard layouts.count >= 2 else { return nil }
        
        var result = ""
        var conversionFound = false
        
        // Try to find which layout the text was typed in and convert to another
        for (sourceIndex, sourceMap) in keyToCharMaps.enumerated() {
            // Create reverse map (character -> keycode)
            var reverseMap: [String: Int] = [:]
            for (keyCode, char) in sourceMap {
                reverseMap[char] = keyCode
            }
            
            // Try to convert each character
            var convertedText = ""
            var allCharsFound = true
            
            for char in text {
                let charString = String(char)
                
                // Check if it's a special character (space, punctuation, etc.)
                if charString.rangeOfCharacter(from: CharacterSet.letters.inverted) != nil {
                    convertedText.append(char)
                    continue
                }
                
                // Find the keycode for this character in source layout
                if let keyCode = reverseMap[charString] {
                    // Find the character for this keycode in target layout
                    var found = false
                    for (targetIndex, targetMap) in keyToCharMaps.enumerated() {
                        if targetIndex != sourceIndex {
                            if let targetChar = targetMap[keyCode] {
                                convertedText.append(targetChar)
                                found = true
                                break
                            }
                        }
                    }
                    if !found {
                        allCharsFound = false
                        break
                    }
                } else {
                    allCharsFound = false
                    break
                }
            }
            
            if allCharsFound && convertedText != text {
                result = convertedText
                conversionFound = true
                break
            }
        }
        
        return conversionFound ? result : nil
    }
}
