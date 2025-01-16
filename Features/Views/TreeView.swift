import SwiftUI

struct TreeView: View {
    @ObservedObject var node: FDDNode
    @Binding var selectedNode: FDDNode?
    @ObservedObject var document: FeaturesDocument

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                TreeNodeView(
                    node: node,
                    selectedNode: $selectedNode,
                    document: document,
                    level: 0
                )
            }
            .padding(.leading, 8)
        }
    }
}
