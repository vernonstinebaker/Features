import SwiftUI
#if os(macOS)
import AppKit
#endif

@main
struct Features: App { // Assuming FeaturesApp.swift per your path
    @State private var showingSaveDialog = false
    @State private var shouldCloseAfterDismiss = false
    @State private var isQuitting = false
    @State private var initialError: ErrorMessage?
    
    var body: some Scene {
        DocumentGroup(newDocument: { FeaturesDocument() }) { file in
            ContentView(document: file.document)
                .environment(\.initialError, initialError)
                .onAppear {
#if os(macOS)
                    // Apply saved size for each document window as it appears.
                    DispatchQueue.main.async {
                        NSApplication.shared.windows.forEach { w in
                            WindowSizePersistence.shared.applySavedSizeOrDefault(to: w)
                        }
                        WindowSizePersistence.shared.start()
                    }
#endif
                }
                .sheet(isPresented: $showingSaveDialog) {
                    if shouldCloseAfterDismiss {
                        shouldCloseAfterDismiss = false
                        DispatchQueue.main.async {
#if os(macOS)
                            if isQuitting {
                                NSApplication.shared.terminate(nil)
                            } else {
                                NSApplication.shared.keyWindow?.close()
                            }
#else
                            // No equivalent on non-macOS platforms
#endif
                        }
                    }
                } content: {
                    SaveDialog(document: file.document) {
                        try? file.document.save(nil)
                        DocumentDirtyTracker.shared.reset()
                        shouldCloseAfterDismiss = true
                        showingSaveDialog = false
                    } onDiscard: {
                        DocumentDirtyTracker.shared.reset()
                        shouldCloseAfterDismiss = true
                        showingSaveDialog = false
                    }
                }
        }
#if os(macOS)
        .defaultSize(width: {
            let w = UserDefaults.standard.double(forKey: "WindowSizePersistence.width")
            return w > 0 ? max(w, 1200) : 1800
        }(), height: {
            let h = UserDefaults.standard.double(forKey: "WindowSizePersistence.height")
            return h > 0 ? max(h, 800) : 1200
        }())
        .commands {
            CommandGroup(after: .newItem) {
                Button("Import…") {
                    ImportCoordinator.importWithUI()
                }
                .keyboardShortcut("i", modifiers: .command)
                Divider()
                Button("Reset Window Size") {
                    WindowSizePersistence.shared.reset()
                }
                .keyboardShortcut("0", modifiers: [.command, .option])
                .help("Clear persisted size and apply default to all windows")
            }
            CommandGroup(replacing: .saveItem) {
                        Button("Save") {
#if os(macOS)
                            NSDocumentController.shared.currentDocument?.save(nil)
#else
                            // No-op on non-macOS platforms
#endif
                        }
                        .keyboardShortcut("s", modifiers: .command)
            }
            CommandGroup(replacing: .windowList) {
                Button("Close") {
                    if DocumentDirtyTracker.shared.isDirty {
                        isQuitting = false
                        showingSaveDialog = true
                    } else {
                        NSApplication.shared.keyWindow?.close()
                    }
                }
                .keyboardShortcut("w", modifiers: .command)
            }
            CommandGroup(replacing: .appTermination) {
                Button("Quit Features") {
                    if DocumentDirtyTracker.shared.isDirty {
                        isQuitting = true
                        showingSaveDialog = true
                    } else {
                        NSApplication.shared.terminate(nil)
                    }
                }
                .keyboardShortcut("q", modifiers: .command)
            }
        }
#endif
    }
}

private struct InitialErrorKey: EnvironmentKey {
    static let defaultValue: ErrorMessage? = nil
}

extension EnvironmentValues {
    var initialError: ErrorMessage? {
        get { self[InitialErrorKey.self] }
        set { self[InitialErrorKey.self] = newValue }
    }
}
