import AppKit
import Carbon.HIToolbox
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    let manager = PortalManager()
    var hotKeys: HotKeyManager?

    private var controlWindow: NSWindow?
    private var overlayWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupOverlayWindow()
        setupControlWindow()
        setupHotKeys()
        manager.start()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func applicationWillTerminate(_ notification: Notification) {
        manager.stop()
    }

    // MARK: - Overlay

    private func setupOverlayWindow() {
        guard let screen = NSScreen.screens.first else { return }

        let panel = NSPanel(
            contentRect: screen.frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false,
            screen: screen
        )
        panel.isFloatingPanel = true
        panel.becomesKeyOnlyIfNeeded = true
        panel.hidesOnDeactivate = false
        panel.worksWhenModal = true
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .screenSaver
        panel.ignoresMouseEvents = true
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        panel.isReleasedWhenClosed = false
        panel.setFrame(screen.frame, display: true)

        let root = PortalOverlay(manager: manager, screenFrame: screen.frame)
        let hosting = NSHostingView(rootView: root)
        hosting.frame = NSRect(origin: .zero, size: screen.frame.size)
        hosting.autoresizingMask = [.width, .height]
        panel.contentView = hosting

        panel.orderFrontRegardless()
        overlayWindow = panel
    }

    // MARK: - Control panel

    private func setupControlWindow() {
        let hosting = NSHostingController(rootView: ControlPanel(manager: manager))
        let window = NSWindow(contentViewController: hosting)
        window.title = "Portals"
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.setContentSize(NSSize(width: 320, height: 320))
        window.center()
        window.isReleasedWhenClosed = false
        window.makeKeyAndOrderFront(nil)
        controlWindow = window
    }

    // MARK: - Hotkeys

    private func setupHotKeys() {
        let hk = HotKeyManager()
        hk.register(keyCode: UInt32(kVK_ANSI_1),
                    modifiers: UInt32(cmdKey | shiftKey)) { [weak self] in
            self?.manager.placePortalAtMouse(slot: .a)
        }
        hk.register(keyCode: UInt32(kVK_ANSI_2),
                    modifiers: UInt32(cmdKey | shiftKey)) { [weak self] in
            self?.manager.placePortalAtMouse(slot: .b)
        }
        hk.register(keyCode: UInt32(kVK_ANSI_R),
                    modifiers: UInt32(cmdKey | shiftKey)) { [weak self] in
            self?.manager.reset()
        }
        hotKeys = hk
    }
}
