import Cocoa
import ApplicationServices

class AccessibilityManager {
    
    func getSelectedText() -> String? {
        // Get the currently focused application
        let systemWideElement = AXUIElementCreateSystemWide()
        
        var focusedApp: AnyObject?
        let appResult = AXUIElementCopyAttributeValue(systemWideElement, kAXFocusedApplicationAttribute as CFString, &focusedApp)
        
        guard appResult == .success, let app = focusedApp else {
            print("Could not get focused application")
            return nil
        }
        
        // Get the focused UI element
        var focusedElement: AnyObject?
        let elementResult = AXUIElementCopyAttributeValue(app as! AXUIElement, kAXFocusedUIElementAttribute as CFString, &focusedElement)
        
        guard elementResult == .success, let element = focusedElement else {
            print("Could not get focused element")
            return nil
        }
        
        // Try to get selected text
        var selectedText: AnyObject?
        let textResult = AXUIElementCopyAttributeValue(element as! AXUIElement, kAXSelectedTextAttribute as CFString, &selectedText)
        
        if textResult == .success, let text = selectedText as? String, !text.isEmpty {
            return text
        }
        
        // Fallback: Try to get text using pasteboard (copy)
        return getTextViaCopy()
    }
    
    private func getTextViaCopy() -> String? {
        // Store current pasteboard content
        let pasteboard = NSPasteboard.general
        let oldContents = pasteboard.string(forType: .string)
        
        // Clear pasteboard
        pasteboard.clearContents()
        
        // Simulate Cmd+C
        let source = CGEventSource(stateID: .hidSystemState)
        
        // Key down
        let cmdCDown = CGEvent(keyboardEventSource: source, virtualKey: 0x08, keyDown: true) // C key
        cmdCDown?.flags = .maskCommand
        cmdCDown?.post(tap: .cghidEventTap)
        
        // Key up
        let cmdCUp = CGEvent(keyboardEventSource: source, virtualKey: 0x08, keyDown: false)
        cmdCUp?.flags = .maskCommand
        cmdCUp?.post(tap: .cghidEventTap)
        
        // Wait a bit for the copy to complete
        usleep(100000) // 100ms
        
        // Get the copied text
        let copiedText = pasteboard.string(forType: .string)
        
        // Restore old contents if different
        if let oldContents = oldContents, oldContents != copiedText {
            pasteboard.clearContents()
            pasteboard.setString(oldContents, forType: .string)
        }
        
        return copiedText
    }
    
    func replaceSelectedText(with text: String) {
        // Copy the new text to pasteboard
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        
        // Simulate Cmd+V to paste
        let source = CGEventSource(stateID: .hidSystemState)
        
        // Key down
        let cmdVDown = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: true) // V key
        cmdVDown?.flags = .maskCommand
        cmdVDown?.post(tap: .cghidEventTap)
        
        // Key up
        let cmdVUp = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: false)
        cmdVUp?.flags = .maskCommand
        cmdVUp?.post(tap: .cghidEventTap)
    }
}
