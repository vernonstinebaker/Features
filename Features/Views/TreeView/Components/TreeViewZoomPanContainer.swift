import SwiftUI

// Deprecated placeholder to remove accidental TreeView container.
// The TreeView should not use a custom ZoomPanContainer.
import SwiftUI

struct TreeViewZoomPanContainer<Content: View>: View {
    init(scale: Binding<CGFloat>, offset: Binding<CGSize>, minScale: CGFloat = 0.2, maxScale: CGFloat = 4.0, fitAction: ((CGSize) -> Void)? = nil, @ViewBuilder content: @escaping () -> Content) {}
    var body: some View { EmptyView() }
}

