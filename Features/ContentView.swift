import SwiftUI

struct ContentView: View {
    @ObservedObject var document: FeaturesDocument
    @Environment(\.undoManager) var undoManager
    @StateObject var uiState = UIState()
    @State private var errorMessage: ErrorMessage? // Updated to custom type

    var body: some View {
        NavigationSplitView {
            if let errorMessage = errorMessage {
                Text("Error: \(errorMessage.message)")
                    .foregroundColor(.red)
                    .padding()
            } else if document.rootNode == nil {
                List {
                    Section("Create Root Node") {
                        Button(action: { document.createRootNode(rootNodeType: .program) }) {
                            Label("Program", systemImage: "folder.badge.plus")
                        }
                        .accessibilityIdentifier("ProgramButton")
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
            #if DEBUG
            // Start the app showing the Parking Lot tab so we can capture FlowLayout logs
            if document.rootNode == nil {
                document.createRootNode(rootNodeType: .program)
                print("[ContentView] DEBUG created root node")
            }
            uiState.selectNode(document.rootNode)
            uiState.setTab(2)
            print("[ContentView] DEBUG onAppear - selectedTab set to 2 (Parking Lot)")
            #else
            uiState.setTab(0)
            #endif
            document.undoManager = undoManager
            uiState.setupSubscriber(document: document)
        }
        .alert(item: $errorMessage) { error in
            Alert(
                title: Text("Document Error"),
                message: Text(error.message),
                dismissButton: .default(Text("OK"))
            )
        }
    }
}

// Custom Identifiable type for errors
struct ErrorMessage: Identifiable {
    let id = UUID()
    let message: String
}
