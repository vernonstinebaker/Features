import SwiftUI

struct ContentView: View {
    @ObservedObject var document: FeaturesDocument
    @State private var selectedNode: FDDNode?

    var body: some View {
        NavigationSplitView {
            TreeView(node: document.rootNode, selectedNode: $selectedNode, document: document)
                .navigationTitle("FDD Tree")
                .onAppear {
                    selectedNode = document.rootNode
                }
        } detail: {
            if let selectedNode = selectedNode {
                NodeViewRouter(node: selectedNode, selectedNode: $selectedNode)
            } else {
                Text("Select a node to view details")
            }
        }
    }
}
