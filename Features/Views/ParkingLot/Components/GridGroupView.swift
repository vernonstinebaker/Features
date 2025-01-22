import SwiftUI
import UniformTypeIdentifiers

struct GridGroupView: View {
    let title: String
    @Binding var items: [Feature]
    let groupId: Int
    let availableWidth: CGFloat
    @State private var draggedItem: Feature?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .center)

            // Calculate the intrinsic width of the content
            let intrinsicWidth = calculateIntrinsicWidth(for: items)
            let finalWidth = min(intrinsicWidth, availableWidth)

            // Use the final width for the GroupFlowLayout
            FlowLayout(spacing: 12) {
                ForEach(items, id: \.self) { item in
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

     // Helper function to calculate the intrinsic width of the content
      private func calculateIntrinsicWidth(for items: [Feature]) -> CGFloat {
          let itemWidth = ViewConstants.width
          let spacing: CGFloat = 12      // Matches FlowLayout spacing
          // For single items, ensure minimum width that looks balanced
          if items.count == 1 {
              return itemWidth 
          }

          let totalWidth = CGFloat(items.count) * itemWidth + CGFloat(items.count - 1) * spacing
          return totalWidth
      }

    // Helper function to create a GridItemView
    private func gridItemView(for item: Feature) -> some View {
        FeatureBoxView(feature: item)
            .overlay(draggedItem == item ? Color.blue.opacity(0.2) : Color.clear)
            .onDrag {
                draggedItem = item
                return NSItemProvider(object: "\(groupId)|\(item.id.uuidString)" as NSString)
            }
            .onDrop(of: [UTType.text], delegate: FeatureDropDelegate(
                feature: item,
                draggedFeature: $draggedItem,
                isDragging: .constant(false)
            ))
    }
}
