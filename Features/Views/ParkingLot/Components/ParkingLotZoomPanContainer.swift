import SwiftUI
import Combine

#if os(macOS)
import AppKit

struct ScrollWheelHandler: NSViewRepresentable {
    let onScrollWheel: (CGFloat, CGFloat) -> Void
    
    func makeNSView(context: Context) -> NSView {
        let view = ScrollWheelView()
        view.onScrollWheel = onScrollWheel
        return view
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {
        if let scrollView = nsView as? ScrollWheelView {
            scrollView.onScrollWheel = onScrollWheel
        }
    }
}

class ScrollWheelView: NSView {
    var onScrollWheel: ((CGFloat, CGFloat) -> Void)?
    
    override func scrollWheel(with event: NSEvent) {
        onScrollWheel?(event.scrollingDeltaX, event.scrollingDeltaY)
        // Don't call super to prevent event propagation if we handle it
    }
    
    override var acceptsFirstResponder: Bool { true }
    
    override func hitTest(_ point: NSPoint) -> NSView? {
        // Allow hit testing but don't consume mouse events for gestures
        return self
    }
}
#else
struct ScrollWheelHandler: View {
    let onScrollWheel: (CGFloat, CGFloat) -> Void
    
    var body: some View {
        Color.clear
    }
}
#endif

struct ParkingLotZoomPanContainer<Content: View>: View {
    @EnvironmentObject private var uiState: UIState
    
    let content: () -> Content
    let minScale: CGFloat
    let maxScale: CGFloat
    let contentBounds: CGRect?
    
    @State private var lastScale: CGFloat = 1.0
    @State private var lastOffset: CGSize = .zero
    @GestureState private var magnification: CGFloat = 1.0
    @GestureState private var dragOffset: CGSize = .zero
    @State private var containerSize: CGSize = .zero
    
    init(
        minScale: CGFloat = 0.3,
        maxScale: CGFloat = 5.0,
        contentBounds: CGRect? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.minScale = minScale
        self.maxScale = maxScale
        self.contentBounds = contentBounds
        self.content = content
    }
    
    var body: some View {
        GeometryReader { geometry in
            content()
                .scaleEffect(uiState.fitCanvasScale * magnification)
                .offset(
                    x: uiState.fitCanvasOffset.width + dragOffset.width,
                    y: uiState.fitCanvasOffset.height + dragOffset.height
                )
                .background(Color(NSColor.controlBackgroundColor))
                .contentShape(Rectangle())
                .focusable()
                .clipped()
                .overlay(
                    ScrollWheelHandler { deltaX, deltaY in
                        let panSensitivity: CGFloat = 2.0
                        let newOffset = CGSize(
                            width: uiState.fitCanvasOffset.width + deltaX * panSensitivity,
                            height: uiState.fitCanvasOffset.height + deltaY * panSensitivity
                        )
                        uiState.fitCanvasOffset = constrainOffset(newOffset, containerSize: geometry.size)
                    }
                )
                .onAppear {
                    containerSize = geometry.size
                    resetZoomAndPan()
                }
                .onChange(of: geometry.size) { _, newSize in
                    containerSize = newSize
                }
        }
            .gesture(
                SimultaneousGesture(
                    MagnificationGesture()
                        .updating($magnification) { value, state, _ in
                            state = value
                        }
                        .onEnded { value in
                            let newScale = uiState.fitCanvasScale * value
                            uiState.fitCanvasScale = min(max(newScale, minScale), maxScale)
                        },
                    DragGesture(minimumDistance: 0)
                        .updating($dragOffset) { value, state, _ in
                            state = value.translation
                        }
                        .onEnded { value in
                            let newOffset = CGSize(
                                width: uiState.fitCanvasOffset.width + value.translation.width,
                                height: uiState.fitCanvasOffset.height + value.translation.height
                            )
                            uiState.fitCanvasOffset = constrainOffset(newOffset, containerSize: containerSize)
                        }
                )
            )

            .onReceive(NotificationCenter.default.publisher(for: .zoomIn)) { _ in
                zoomIn()
            }
            .onReceive(NotificationCenter.default.publisher(for: .zoomOut)) { _ in
                zoomOut()
            }
            .onReceive(NotificationCenter.default.publisher(for: .resetZoom)) { _ in
                resetZoomAndPan()
            }
            .onReceive(NotificationCenter.default.publisher(for: .panUp)) { _ in
                panUp()
            }
            .onReceive(NotificationCenter.default.publisher(for: .panDown)) { _ in
                panDown()
            }
            .onReceive(NotificationCenter.default.publisher(for: .panLeft)) { _ in
                panLeft()
            }
            .onReceive(NotificationCenter.default.publisher(for: .panRight)) { _ in
                panRight()
            }
    }
    
    private func zoomIn() {
        let newScale = uiState.fitCanvasScale * 1.2
        uiState.fitCanvasScale = min(newScale, maxScale)
    }
    
    private func zoomOut() {
        let newScale = uiState.fitCanvasScale / 1.2
        uiState.fitCanvasScale = max(newScale, minScale)
    }
    
    private func resetZoom() {
        uiState.fitCanvasScale = 1.0
        uiState.fitCanvasOffset = .zero
    }
    
    private func resetZoomAndPan() {
        uiState.fitCanvasScale = 1.0
        uiState.fitCanvasOffset = .zero
    }
    
    private func panUp() {
        let newOffset = CGSize(
            width: uiState.fitCanvasOffset.width,
            height: uiState.fitCanvasOffset.height + 50
        )
        uiState.fitCanvasOffset = constrainOffset(newOffset, containerSize: containerSize)
    }
    
    private func panDown() {
        let newOffset = CGSize(
            width: uiState.fitCanvasOffset.width,
            height: uiState.fitCanvasOffset.height - 50
        )
        uiState.fitCanvasOffset = constrainOffset(newOffset, containerSize: containerSize)
    }
    
    private func panLeft() {
        let newOffset = CGSize(
            width: uiState.fitCanvasOffset.width + 50,
            height: uiState.fitCanvasOffset.height
        )
        uiState.fitCanvasOffset = constrainOffset(newOffset, containerSize: containerSize)
    }
    
    private func panRight() {
        let newOffset = CGSize(
            width: uiState.fitCanvasOffset.width - 50,
            height: uiState.fitCanvasOffset.height
        )
        uiState.fitCanvasOffset = constrainOffset(newOffset, containerSize: containerSize)
    }
    
    private func constrainOffset(_ offset: CGSize, containerSize: CGSize) -> CGSize {
        guard let bounds = contentBounds else {
            return offset // No bounds specified, allow unlimited panning
        }
        
        // Calculate the scaled content dimensions
        let scaledContentWidth = bounds.width * uiState.fitCanvasScale
        let scaledContentHeight = bounds.height * uiState.fitCanvasScale
        
        // Calculate the maximum allowed pan distance
        // Allow panning until the content edge reaches the container edge
        let maxPanLeft = max(0, scaledContentWidth - containerSize.width)
        let maxPanUp = max(0, scaledContentHeight - containerSize.height)
        
        // Allow some over-pan for better UX (10% of container size)
        let overPanBufferX = containerSize.width * 0.1
        let overPanBufferY = containerSize.height * 0.1
        
        // Constrain the offset to keep content visible while allowing some over-pan
        let constrainedX = max(min(offset.width, overPanBufferX), -maxPanLeft - overPanBufferX)
        let constrainedY = max(min(offset.height, overPanBufferY), -maxPanUp - overPanBufferY)
        
        return CGSize(width: constrainedX, height: constrainedY)
    }
}