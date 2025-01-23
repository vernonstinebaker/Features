import SwiftUI

@main
struct Features: App {
    var body: some Scene {
        DocumentGroup(newDocument: { FeaturesDocument() }) { file in
            ContentView(document: file.document)
                .environmentObject(file.document.appState)
        }
    }
}
