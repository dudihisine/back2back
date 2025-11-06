import SwiftUI
import Carbon

@main
struct Back2BackApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            ContentView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var converter: LayoutConverter?
    var shortcutManager: KeyboardShortcutManager?
    var accessibilityManager: AccessibilityManager?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Create menu bar item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem?.button {
            button.title = "⌨️"
        }
        
        // Create menu
        let menu = NSMenu()
        
        menu.addItem(NSMenuItem(title: "Back2Back", action: nil, keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        
        let shortcutItem = NSMenuItem(title: "Keyboard Shortcut: ⌘⇧L", action: nil, keyEquivalent: "")
        shortcutItem.isEnabled = false
        menu.addItem(shortcutItem)
        
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q"))
        
        statusItem?.menu = menu
        
        // Initialize components
        converter = LayoutConverter()
        accessibilityManager = AccessibilityManager()
        
        // Check accessibility permissions
        checkAccessibilityPermissions()
        
        // Setup keyboard shortcut (Cmd+Shift+L)
        shortcutManager = KeyboardShortcutManager { [weak self] in
            self?.handleShortcut()
        }
    }
    
    func checkAccessibilityPermissions() {
        let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        let accessEnabled = AXIsProcessTrustedWithOptions(options)
        
        if !accessEnabled {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                let alert = NSAlert()
                alert.messageText = "Accessibility Permission Required"
                alert.informativeText = "Back2Back needs accessibility permissions to read selected text and replace it. Please grant permission in System Settings."
                alert.alertStyle = .warning
                alert.addButton(withTitle: "OK")
                alert.runModal()
            }
        }
    }
    
    func handleShortcut() {
        guard let accessibilityManager = accessibilityManager,
              let converter = converter else { return }
        
        // Get selected text
        guard let selectedText = accessibilityManager.getSelectedText() else {
            showNotification(title: "No Text Selected", message: "Please select text to convert")
            return
        }
        
        // Convert text
        guard let convertedText = converter.convertText(selectedText) else {
            showNotification(title: "Conversion Failed", message: "Could not convert the selected text")
            return
        }
        
        // Replace text
        accessibilityManager.replaceSelectedText(with: convertedText)
        
        showNotification(title: "Text Converted", message: "Successfully converted text between layouts")
    }
    
    func showNotification(title: String, message: String) {
        let notification = NSUserNotification()
        notification.title = title
        notification.informativeText = message
        notification.soundName = nil
        NSUserNotificationCenter.default.deliver(notification)
    }
    
    @objc func quit() {
        NSApplication.shared.terminate(nil)
    }
}
