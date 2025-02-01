import SwiftUI

struct ContentView: View {
    @ObservedObject var document: FeaturesDocument
    @Environment(\.undoManager) var undoManager
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationSplitView {
            if appState.rootNode == nil {
                List {
                    Section("Create Root Node") {
                        Button(action: { appState.createRootNode(rootNodeType: .program) }) {
                            Label("Program", systemImage: "folder.badge.plus")
                        }
                        Button(action: { appState.createRootNode(rootNodeType: .project) }) {
                            Label("Project", systemImage: "folder.badge.plus")
                        }
                    }
                }
                .listStyle(.sidebar)
            } else {
                TreeView(node: appState.rootNode!, document: document)
                    .navigationTitle("FDD Tree")
                    .onAppear { appState.selectNode(node: appState.rootNode) }
            }
        } detail: {
            if appState.selectedNode != nil {
                ViewManager()
                    .environmentObject(appState)
            } else {
                Text("Select a node to view details")
            }
        }
        .onAppear {
           appState.undoManager = undoManager
           document.undoManager = undoManager
           
        }
    }
}
