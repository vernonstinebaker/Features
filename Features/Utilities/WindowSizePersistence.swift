import Foundation
#if os(macOS)
import AppKit
#endif

#if os(macOS)
final class WindowSizePersistence {
    static let shared = WindowSizePersistence()
    private let widthKey = "WindowSizePersistence.width"
    private let heightKey = "WindowSizePersistence.height"
    private let minSize = NSSize(width: 1200, height: 800)
    private let defaultSize = NSSize(width: 1800, height: 1200)
    private var observation: Any?
    private var isObserving = false

    private init() {}

    func applySavedSizeOrDefault(to window: NSWindow) {
        let savedWidth = UserDefaults.standard.double(forKey: widthKey)
        let savedHeight = UserDefaults.standard.double(forKey: heightKey)
        let size: NSSize
        if savedWidth > 0 && savedHeight > 0 {
            size = NSSize(width: max(savedWidth, minSize.width), height: max(savedHeight, minSize.height))
        } else {
            size = defaultSize
        }
        window.setContentSize(size)
        window.minSize = minSize
    }

    func start() {
        guard !isObserving else { return }
        isObserving = true
        let center = NotificationCenter.default
        let handler: (Notification) -> Void = { [weak self] notification in
            guard let self = self, let window = notification.object as? NSWindow else { return }
            self.persist(size: window.frame.size)
        }
        center.addObserver(forName: NSWindow.didEndLiveResizeNotification, object: nil, queue: .main, using: handler)
        center.addObserver(forName: NSWindow.didResizeNotification, object: nil, queue: .main, using: handler)
        center.addObserver(forName: NSWindow.didBecomeMainNotification, object: nil, queue: .main) { [weak self] note in
            guard let window = note.object as? NSWindow else { return }
            // Apply saved size when window becomes main (covers newly created document windows)
            self?.applySavedSizeOrDefault(to: window)
        }
        center.addObserver(forName: NSWindow.willCloseNotification, object: nil, queue: .main) { [weak self] _ in
            self?.isObserving = false
        }
    }

    func reset() {
        UserDefaults.standard.removeObject(forKey: widthKey)
        UserDefaults.standard.removeObject(forKey: heightKey)
        // Reapply default to all current windows
        for window in NSApplication.shared.windows {
            applySavedSizeOrDefault(to: window)
        }
    }

    private func persist(size: NSSize) {
        UserDefaults.standard.set(size.width, forKey: widthKey)
        UserDefaults.standard.set(size.height, forKey: heightKey)
    }
}
#endif
