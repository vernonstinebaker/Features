import SwiftUI

struct ContentView: View {
    @ObservedObject var document: FeaturesDocument
    @State private var selectedNode: FDDNode?

    var body: some View {
        NavigationSplitView {
            // Master View (TreeView)
            TreeView(node: document.rootNode, selectedNode: $selectedNode, document: document)
                .navigationTitle("FDD Tree")
        } detail: {
            // Detail View (NodeDetailView)
            if let selectedNode = selectedNode {
                NodeViewRouter(node: selectedNode)
            } else {
                Text("Select a node to view details")
            }
        }
    }
}

