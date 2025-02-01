import SwiftUI
import AppKit

@main
struct Features: App {
    var body: some Scene {
        DocumentGroup(newDocument: { FeaturesDocument() }) { file in
            ContentView(document: file.document)
                .environmentObject(file.document.appState)
        }
        .onChange(of: scenePhase) { 
            if scenePhase == .background {
                 // Explicitly trigger autosave on background
                NSDocumentController.shared.currentDocument?.autosave(withImplicitCancellability: true) { success in
                    if success != nil {
                        print("Failed to autosave document on background")
                    }
                }
           }
       }
    }
    @Environment(\.scenePhase) private var scenePhase
}
