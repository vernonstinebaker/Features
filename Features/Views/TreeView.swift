import SwiftUI

struct TreeView: View {
    @ObservedObject var node: FDDNode
    @Binding var selectedNode: FDDNode?
    @ObservedObject var document: FeaturesDocument

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 4) {
                TreeNodeView(node: node, selectedNode: $selectedNode, document: document)
            }
            .padding(.leading, 8) // Add some padding for the root node
        }
    }
}
