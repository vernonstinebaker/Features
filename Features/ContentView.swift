import SwiftUI

struct ContentView: View {
    @ObservedObject var document: FeaturesDocument
    @Environment(\.undoManager) var undoManager
    @StateObject var uiState = UIState()

    var body: some View {
        NavigationSplitView {
            if document.rootNode == nil {
                List {
                    Section("Create Root Node") {
                        Button(action: { document.createRootNode(rootNodeType: .program) }) {
                            Label("Program", systemImage: "folder.badge.plus")
                        }
                        Button(action: { document.createRootNode(rootNodeType: .project) }) {
                            Label("Project", systemImage: "folder.badge.plus")
                        }
                    }
                }
                .listStyle(.sidebar)
            } else {
                TreeView(node: document.rootNode!, document: document)
                    .navigationTitle("FDD Tree")
                    .onAppear { uiState.selectNode(document.rootNode) }
            }
        } detail: {
            if uiState.selectedNode != nil {
                ViewManager()
                    .environmentObject(uiState)
                    .environmentObject(document)
            } else {
                Text("Select a node to view details")
            }
        }
        .environmentObject(uiState)
        .onAppear {
            uiState.setTab(0)
            document.undoManager = undoManager
            uiState.setupSubscriber(document: document)
        }
    }
}
