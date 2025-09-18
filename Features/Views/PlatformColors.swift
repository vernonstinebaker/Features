import SwiftUI

extension Color {
    /// Cross-platform window background color (maps to NSColor.windowBackgroundColor / UIColor.systemBackground)
    static var platformWindowBackground: Color {
        #if os(macOS)
        return Color(nsColor: NSColor.windowBackgroundColor)
        #else
        return Color(UIColor.systemBackground)
        #endif
    }

    /// Cross-platform control background color (maps to NSColor.controlBackgroundColor / UIColor.secondarySystemBackground)
    static var platformControlBackground: Color {
        #if os(macOS)
        return Color(nsColor: NSColor.controlBackgroundColor)
        #else
        return Color(UIColor.secondarySystemBackground)
        #endif
    }

    /// Cross-platform separator color
    static var platformSeparatorColor: Color {
        #if os(macOS)
        return Color(nsColor: NSColor.separatorColor)
        #else
        return Color(UIColor.separator)
        #endif
    }
}
