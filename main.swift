import Carbon.HIToolbox
import SwiftUI

// Lets the clock be dragged by any part of it. Starting the drag ourselves works on every macOS
// version, unlike relying on isMovableByWindowBackground, which newer versions ignore for this view.
final class DragView<Content: View>: NSHostingView<Content> {
    override func mouseDown(with event: NSEvent) {
        window?.performDrag(with: event)
    }
}

final class App: NSObject, NSApplicationDelegate {
    let panel = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
                        backing: .buffered, defer: false)

    func applicationDidFinishLaunching(_: Notification) {
        panel.contentView = DragView(rootView: ClockView { [weak self] in self?.resize(to: $0) })
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]

        let placed = panel.setFrameUsingName("clock")
        panel.layoutIfNeeded()
        if !placed || !NSScreen.screens.contains(where: { $0.frame.intersects(panel.frame) }), let screen = NSScreen.main {
            panel.setFrameOrigin(NSPoint(x: screen.visibleFrame.maxX - panel.frame.width - 24,
                                         y: screen.visibleFrame.minY + 24))
        }
        panel.setFrameAutosaveName("clock")
        panel.orderFrontRegardless()
        registerHotKey()
    }

    // Grow and shrink around the centre, so the clock stays where it was put.
    func resize(to size: CGSize) {
        guard panel.frame.size != size else { return }
        panel.setFrame(NSRect(x: panel.frame.midX - size.width / 2, y: panel.frame.midY - size.height / 2,
                              width: size.width, height: size.height), display: true)
    }

    // Ctrl-Option-T shows or hides the clock. Carbon hot keys need no Accessibility permission.
    func registerHotKey() {
        var pressed = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            delegate.toggle()
            return noErr
        }, 1, &pressed, nil, nil)
        var key: EventHotKeyRef?
        let status = RegisterEventHotKey(UInt32(kVK_ANSI_T), UInt32(controlKey | optionKey), EventHotKeyID(signature: 0x5449_434B, id: 1),
                                         GetApplicationEventTarget(), 0, &key)
        if status != noErr { NSLog("Tick: could not register ctrl-option-T (%d)", status) }
    }

    func toggle() {
        if panel.isVisible { panel.orderOut(nil) } else { panel.orderFrontRegardless() }
    }

    // There is no Dock icon, so opening the app again brings a hidden clock back.
    func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        panel.orderFrontRegardless()
        return false
    }
}

let delegate = App()
NSApplication.shared.setActivationPolicy(.accessory)
NSApplication.shared.delegate = delegate
NSApplication.shared.run()
