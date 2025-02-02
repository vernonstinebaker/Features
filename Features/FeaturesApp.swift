import SwiftUI

@main
struct Features: App {
    @State private var showingSaveDialog = false
    @State private var shouldCloseAfterDismiss = false
    @State private var isQuitting = false  // New state to track quit vs close
    
    var body: some Scene {
        DocumentGroup(newDocument: { FeaturesDocument() }) { file in
            ContentView(document: file.document)
                .environmentObject(file.document.appState)
                .sheet(isPresented: $showingSaveDialog) {
                    if shouldCloseAfterDismiss {
                        shouldCloseAfterDismiss = false
                        DispatchQueue.main.async {
                            if isQuitting {
                                NSApplication.shared.terminate(nil)
                            } else {
                                NSApplication.shared.keyWindow?.close()
                            }
                        }
                    }
                } content: {
                    SaveDialog(document: file.document) {
                        // Save action
                        try? file.document.save(nil)
                        DocumentDirtyTracker.shared.reset()
                        shouldCloseAfterDismiss = true
                        showingSaveDialog = false
                    } onDiscard: {
                        // Discard action
                        DocumentDirtyTracker.shared.reset()
                        shouldCloseAfterDismiss = true
                        showingSaveDialog = false
                    }
                }
        }
        .commands {
            CommandGroup(replacing: .saveItem) {
                Button("Save") {
                    NSDocumentController.shared.currentDocument?.save(nil)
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
    }
}
