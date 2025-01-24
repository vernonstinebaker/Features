import SwiftUI

struct ContentView: View {
    @ObservedObject var document: FeaturesDocument
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationSplitView {
           if appState.rootNode == nil {
                List {
                    Section("Create Root Node") {
                        Button(action: {
                            appState.createRootNode(rootNodeType: .program)
                        }) {
                            Label("Program", systemImage: "folder.badge.plus")
                        }
                        .accessibilityIdentifier("programButton")
                        
                        Button(action: {
                           appState.createRootNode(rootNodeType: .project)
                        }) {
                            Label("Project", systemImage: "folder.badge.plus")
                        }
                        .accessibilityIdentifier("projectButton")
                    }
                }
                .listStyle(.sidebar)
                .accessibilityIdentifier("fddiTreeList")
                .frame(minWidth: 200)

            } else {
            
                TreeView(node: appState.rootNode!, document: document)
                    .navigationTitle("FDD Tree")
                    .onAppear {
                        appState.selectNode(node: appState.rootNode)
                    }
            }
        } detail: {
            if appState.selectedNode != nil {
                ViewManager()
                    .environmentObject(appState) // Pass appState here
            } else {
                Text("Select a node to view details")
            }
        }
        .onAppear {
          appState.load()
        }
    }
}
