import SwiftUI
import UniformTypeIdentifiers

struct GridGroupView: View {
    let title: String
    @Binding var items: [Feature]
    let groupId: Int
    let availableWidth: CGFloat
    @Binding var draggedItem: Feature?
    var getUndoManager: (() -> UndoManager?)?
    @EnvironmentObject var document: FeaturesDocument

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .center)

            let intrinsicWidth = calculateIntrinsicWidth(for: items)
            let finalWidth = min(intrinsicWidth, availableWidth)

            FlowLayout(spacing: 12) {
                ForEach(items, id: \.id) { item in
                    gridItemView(for: item)
                }
            }
            .frame(width: finalWidth, alignment: .leading)
            .animation(.default, value: items)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }

    private func calculateIntrinsicWidth(for items: [Feature]) -> CGFloat {
        let itemWidth = ViewConstants.width
        let spacing: CGFloat = 12
        if items.isEmpty {
            return 0
        }
        if items.count == 1 {
            return itemWidth
        }
        let totalWidth = CGFloat(items.count) * itemWidth + CGFloat(items.count - 1) * spacing
        return totalWidth
    }

    private func gridItemView(for item: Feature) -> some View {
        FeatureBoxView(
            featureName: Binding(
                get: { item.name },
                set: { newValue in
                    item.name = newValue
                }
            ),
            feature: item)
            .overlay(draggedItem == item ? Color.blue.opacity(0.2) : Color.clear)
            .onDrag {
                draggedItem = item
                return NSItemProvider(object: "\(groupId)|\(item.id.uuidString)" as NSString)
            }
            .onDrop(of: [UTType.text], delegate: FeatureDropDelegate(
                feature: item,
                draggedFeature: $draggedItem,
                items: Binding(
                    get: { items },
                    set: { newItems in
                        if let newItems = newItems {
                            items = newItems
                        }
                    }
                ),
                getUndoManager: { document.undoManager }
            ))
    }
}
