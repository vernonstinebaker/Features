import SwiftUI
import Foundation

// MARK: - Data Models
struct ParkingLotGroup: Identifiable {
    let id = UUID()
    let title: String
    let features: [Feature]
    var arrangement: GroupArrangement?
    var position: CGRect?
}

struct GroupArrangement {
    let columns: Int
    let rows: Int
    let contentSize: CGSize
    let totalSize: CGSize
    let scale: CGFloat
}

struct OptimalLayoutResult {
    let scale: CGFloat
    let groups: [ParkingLotGroup]
    let efficiency: CGFloat
    let totalRows: Int
    let utilization: CGFloat
}

// MARK: - Enhanced Layout Calculator
class OptimalParkingLotLayoutCalculator {
    private let canvasSize: CGSize
    private let featureAspectRatio: CGFloat
    private let spacing: CGFloat
    private let margin: CGFloat
    private let groupPadding: CGFloat
    private let headerHeight: CGFloat
    
    init(canvasSize: CGSize,
         featureAspectRatio: CGFloat = ViewConstants.width / ViewConstants.height,
         spacing: CGFloat = 12,
         margin: CGFloat = 20,
         groupPadding: CGFloat = 12,
         headerHeight: CGFloat = 32) {
        self.canvasSize = canvasSize
        self.featureAspectRatio = featureAspectRatio
        self.spacing = spacing
        self.margin = margin
        self.groupPadding = groupPadding
        self.headerHeight = headerHeight
    }
    
    // MARK: - Public Interface
    
    func calculateOptimalLayout(for groupInputs: [ParkingLotFitGroupInput]) -> OptimalLayoutResult? {
        guard !groupInputs.isEmpty else { return nil }
        
        let groups = groupInputs.map { input in
            ParkingLotGroup(title: input.title, features: input.features)
        }
        
        // Binary search for optimal scale
        var bestScale: CGFloat = 0
        var bestLayouts: [GroupArrangement] = []
        var bestPositions: [CGRect] = []
        
        var low: CGFloat = 0.1
        var high = min(canvasSize.width, canvasSize.height) / 100
        
        for _ in 0..<25 {
            let mid = (low + high) / 2
            let result = tryLayout(groups: groups, scale: mid)
            
            if result.success {
                bestScale = mid
                bestLayouts = result.layouts
                bestPositions = result.positions
                low = mid
            } else {
                high = mid
            }
            
            if high - low < 0.01 { break }
        }
        
        guard bestScale > 0 else { return nil }
        
        // Create final result
        var resultGroups: [ParkingLotGroup] = []
        for (index, group) in groups.enumerated() {
            var updatedGroup = group
            if index < bestLayouts.count {
                updatedGroup.arrangement = bestLayouts[index]
            }
            if index < bestPositions.count {
                updatedGroup.position = bestPositions[index]
            }
            resultGroups.append(updatedGroup)
        }
        
        let efficiency = calculateEfficiency(layouts: bestLayouts)
        let utilization = calculateUtilization(positions: bestPositions)
        let totalRows = calculateTotalRows(positions: bestPositions, scale: bestScale)
        
        return OptimalLayoutResult(
            scale: bestScale,
            groups: resultGroups,
            efficiency: efficiency,
            totalRows: totalRows,
            utilization: utilization
        )
    }
    
    // MARK: - Private Methods
    
    private func calculateGroupDimensions(featureCount: Int, columns: Int, scale: CGFloat) -> GroupArrangement {
        let rows = Int(ceil(Double(featureCount) / Double(columns)))
        
        let featureWidth = ViewConstants.width * scale
        let featureHeight = ViewConstants.height * scale
        
        let contentWidth = CGFloat(columns) * featureWidth + CGFloat(max(0, columns - 1)) * spacing
        let contentHeight = CGFloat(rows) * featureHeight + CGFloat(max(0, rows - 1)) * spacing
        
        let totalWidth = contentWidth + 2 * groupPadding
        let totalHeight = contentHeight + 2 * groupPadding + headerHeight
        
        return GroupArrangement(
            columns: columns,
            rows: rows,
            contentSize: CGSize(width: contentWidth, height: contentHeight),
            totalSize: CGSize(width: totalWidth, height: totalHeight),
            scale: scale
        )
    }
    
    private func findOptimalArrangement(featureCount: Int, scale: CGFloat) -> GroupArrangement {
        var bestColumns = 1
        var bestAspectRatio = CGFloat.greatestFiniteMagnitude
        
        // Try different column configurations
        for columns in 1...min(featureCount, 10) { // Limit to reasonable column counts
            let arrangement = calculateGroupDimensions(
                featureCount: featureCount,
                columns: columns,
                scale: scale
            )
            
            // Calculate aspect ratio (closer to 1.0 is better)
            let aspectRatio = max(arrangement.totalSize.width / arrangement.totalSize.height,
                                arrangement.totalSize.height / arrangement.totalSize.width)
            
            if aspectRatio < bestAspectRatio {
                bestAspectRatio = aspectRatio
                bestColumns = columns
            }
        }
        
        return calculateGroupDimensions(
            featureCount: featureCount,
            columns: bestColumns,
            scale: scale
        )
    }
    
    private func tryLayout(groups: [ParkingLotGroup], scale: CGFloat) -> (success: Bool, layouts: [GroupArrangement], positions: [CGRect]) {
        let packer = EnhancedBinPacker(width: canvasSize.width, height: canvasSize.height, margin: margin)
        var layouts: [GroupArrangement] = []
        var positions: [CGRect] = []
        
        // Create groups with their optimal arrangements
        let groupsWithLayouts = groups.map { group in
            (group, findOptimalArrangement(featureCount: group.features.count, scale: scale))
        }
        
        // Sort by area (largest first) for better packing
        let sortedGroups = groupsWithLayouts.enumerated().sorted { first, second in
            let area1 = first.element.1.totalSize.width * first.element.1.totalSize.height
            let area2 = second.element.1.totalSize.width * second.element.1.totalSize.height
            return area1 > area2
        }
        
        // Initialize arrays with correct size
        layouts = Array(repeating: GroupArrangement(columns: 1, rows: 1, contentSize: .zero, totalSize: .zero, scale: scale), count: groups.count)
        positions = Array(repeating: .zero, count: groups.count)
        
        for (originalIndex, (_, layout)) in sortedGroups {
            guard let position = packer.findPlacement(
                width: layout.totalSize.width,
                height: layout.totalSize.height
            ) else {
                return (false, [], [])
            }
            
            // Store in original order
            layouts[originalIndex] = layout
            positions[originalIndex] = position
        }
        
        return (true, layouts, positions)
    }
    
    private func calculateEfficiency(layouts: [GroupArrangement]) -> CGFloat {
        let totalGroupArea = layouts.reduce(0) { $0 + ($1.totalSize.width * $1.totalSize.height) }
        let canvasArea = canvasSize.width * canvasSize.height
        return min(100, (totalGroupArea / canvasArea) * 100)
    }
    
    private func calculateUtilization(positions: [CGRect]) -> CGFloat {
        guard !positions.isEmpty else { return 0 }
        
        let totalUsedArea = positions.reduce(0) { $0 + ($1.width * $1.height) }
        let canvasArea = canvasSize.width * canvasSize.height
        return min(100, (totalUsedArea / canvasArea) * 100)
    }
    
    private func calculateTotalRows(positions: [CGRect], scale: CGFloat) -> Int {
        guard !positions.isEmpty else { return 0 }
        
        let rowHeight = ViewConstants.height * scale + spacing
        let maxY = positions.map { $0.maxY }.max() ?? 0
        return Int(ceil(maxY / rowHeight))
    }
}

// MARK: - Enhanced Bin Packer
public class EnhancedBinPacker {
    private let width: CGFloat
    private let height: CGFloat
    private let margin: CGFloat
    private var usedAreas: [CGRect] = []
    private var freeRectangles: [CGRect]
    
    public init(width: CGFloat, height: CGFloat, margin: CGFloat) {
        self.width = width
        self.height = height
        self.margin = margin
        self.freeRectangles = [CGRect(x: margin, y: margin, 
                                    width: width - 2 * margin, 
                                    height: height - 2 * margin)]
    }
    
    public func findPlacement(width groupWidth: CGFloat, height groupHeight: CGFloat) -> CGRect? {
        var bestRect: CGRect?
        var bestRectIndex = -1
        var bestShortSideFit = CGFloat.greatestFiniteMagnitude
        var bestLongSideFit = CGFloat.greatestFiniteMagnitude
        
        // Try to find the best fitting free rectangle
        for (index, freeRect) in freeRectangles.enumerated() {
            if freeRect.width >= groupWidth && freeRect.height >= groupHeight {
                let leftoverHorizontal = freeRect.width - groupWidth
                let leftoverVertical = freeRect.height - groupHeight
                let shortSideFit = min(leftoverHorizontal, leftoverVertical)
                let longSideFit = max(leftoverHorizontal, leftoverVertical)
                
                if shortSideFit < bestShortSideFit || (shortSideFit == bestShortSideFit && longSideFit < bestLongSideFit) {
                    let candidateRect = CGRect(x: freeRect.minX, y: freeRect.minY, 
                                            width: groupWidth, height: groupHeight)
                    
                    // Verify no collision with already placed rectangles
                    if !hasCollision(with: candidateRect) {
                        bestRect = candidateRect
                        bestShortSideFit = shortSideFit
                        bestLongSideFit = longSideFit
                        bestRectIndex = index
                    }
                }
            }
        }
        
        guard let placementRect = bestRect, bestRectIndex >= 0 else {
            print("DEBUG: findPlacement failed - bestRect: \(String(describing: bestRect)), bestRectIndex: \(bestRectIndex)")
            print("DEBUG: freeRectangles count: \(freeRectangles.count)")
            for (i, rect) in freeRectangles.enumerated() {
                print("DEBUG: freeRect[\(i)]: \(rect)")
            }
            return nil
        }
        
        // Remove the used rectangle and split the remaining space
        let usedRect = freeRectangles.remove(at: bestRectIndex)
        
        // Add to used areas first
        usedAreas.append(placementRect)
        
        // Create fragments from the used rectangle by subtracting the placed rectangle
        let fragments = subtractRect(from: usedRect, subtract: placementRect)
        freeRectangles.append(contentsOf: fragments)
        
        // Subtract the placed rectangle from all other overlapping free rectangles
        subtractRectFromFreeRectangles(placementRect)
        
        // Clean up overlapping rectangles
        pruneFreeList()
        
        return placementRect
    }
    
    private func hasCollision(with rect: CGRect) -> Bool {
        for usedRect in usedAreas {
            if rect.intersects(usedRect) {
                return true
            }
        }
        return false
    }
    
    private func subtractRectFromFreeRectangles(_ rectToSubtract: CGRect) {
        var i = 0
        while i < freeRectangles.count {
            if freeRectangles[i].intersects(rectToSubtract) {
                let originalRect = freeRectangles.remove(at: i)
                let fragments = subtractRect(from: originalRect, subtract: rectToSubtract)
                freeRectangles.append(contentsOf: fragments)
            } else {
                i += 1
            }
        }
    }
    
    private func subtractRect(from original: CGRect, subtract: CGRect) -> [CGRect] {
        var fragments: [CGRect] = []
        
        // If no intersection, return original
        guard original.intersects(subtract) else {
            return [original]
        }
        
        // Left fragment
        if original.minX < subtract.minX {
            fragments.append(CGRect(
                x: original.minX,
                y: original.minY,
                width: subtract.minX - original.minX,
                height: original.height
            ))
        }
        
        // Right fragment
        if original.maxX > subtract.maxX {
            fragments.append(CGRect(
                x: subtract.maxX,
                y: original.minY,
                width: original.maxX - subtract.maxX,
                height: original.height
            ))
        }
        
        // Top fragment
        if original.minY < subtract.minY {
            fragments.append(CGRect(
                x: max(original.minX, subtract.minX),
                y: original.minY,
                width: min(original.maxX, subtract.maxX) - max(original.minX, subtract.minX),
                height: subtract.minY - original.minY
            ))
        }
        
        // Bottom fragment
        if original.maxY > subtract.maxY {
            fragments.append(CGRect(
                x: max(original.minX, subtract.minX),
                y: subtract.maxY,
                width: min(original.maxX, subtract.maxX) - max(original.minX, subtract.minX),
                height: original.maxY - subtract.maxY
            ))
        }
        
        // Filter out empty rectangles
        return fragments.filter { $0.width > 0 && $0.height > 0 }
    }
    
    private func addNewFreeRectangles(from usedRect: CGRect, excluding placedRect: CGRect) {
        // This method is now handled by subtractRectFromFreeRectangles
        // We don't need to add new rectangles here since the subtraction handles it
    }
    
    private func pruneFreeList() {
        var i = 0
        while i < freeRectangles.count {
            var j = i + 1
            while j < freeRectangles.count {
                if freeRectangles[i].contains(freeRectangles[j]) {
                    freeRectangles.remove(at: j)
                } else if freeRectangles[j].contains(freeRectangles[i]) {
                    freeRectangles.remove(at: i)
                    i -= 1
                    break
                } else {
                    j += 1
                }
            }
            i += 1
        }
    }
}

// MARK: - SwiftUI Integration Components

struct OptimalParkingLotCanvas: View {
    let layoutResult: OptimalLayoutResult
    let spacing: CGFloat
    let groupPadding: CGFloat
    let headerHeight: CGFloat
    
    private let colors: [Color] = [.red, .blue, .green, .orange, .purple, .pink, .yellow, .teal, .indigo, .brown]
    
    var body: some View {
        let canvasWidth = layoutResult.groups.compactMap { $0.position?.maxX }.max() ?? 400
        let canvasHeight = layoutResult.groups.compactMap { $0.position?.maxY }.max() ?? 300
        
        ZStack(alignment: .topLeading) {
            // Canvas background
            Rectangle()
                .fill(Color.gray.opacity(0.05))
                .overlay(
                    Rectangle()
                        .stroke(Color.primary.opacity(0.3), lineWidth: 1)
                )
                .frame(width: canvasWidth + 40, height: canvasHeight + 40)
            
            // Groups container
            ZStack(alignment: .topLeading) {
                ForEach(Array(layoutResult.groups.enumerated()), id: \.element.id) { index, group in
                    if let arrangement = group.arrangement, let position = group.position {
                        OptimalGroupView(
                            group: group,
                            arrangement: arrangement,
                            position: position,
                            color: colors[index % colors.count],
                            scale: layoutResult.scale,
                            spacing: spacing,
                            groupPadding: groupPadding,
                            headerHeight: headerHeight
                        )
                    }
                }
            }
            .frame(width: canvasWidth + 40, height: canvasHeight + 40, alignment: .topLeading)
        }
    }
}

struct OptimalGroupView: View {
    let group: ParkingLotGroup
    let arrangement: GroupArrangement
    let position: CGRect
    let color: Color
    let scale: CGFloat
    let spacing: CGFloat
    let groupPadding: CGFloat
    let headerHeight: CGFloat
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            // Group background - use calculated total size to match bin packer expectations
            RoundedRectangle(cornerRadius: 8 * scale)
                .fill(color.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 8 * scale)
                        .stroke(color, lineWidth: 2 * scale)
                )
                .frame(width: arrangement.totalSize.width, height: arrangement.totalSize.height)
            
            VStack(alignment: .leading, spacing: 0) {
                // Group header - ensure it fits exactly within calculated headerHeight
                Text(group.title)
                    .font(.system(size: max(14, 18 * scale), weight: .bold))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .frame(height: headerHeight)
                    .padding(.horizontal, groupPadding)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.yellow.opacity(0.7))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(color, lineWidth: 2),
                        alignment: .center
                    )
                
                // Features grid - use exact content area dimensions
                VStack(alignment: .leading, spacing: spacing) {
                    ForEach(0..<arrangement.rows, id: \.self) { row in
                        HStack(alignment: .top, spacing: spacing) {
                            ForEach(0..<arrangement.columns, id: \.self) { column in
                                let index = row * arrangement.columns + column
                                if index < group.features.count {
                                    FeatureBoxView(
                                        featureName: .constant(group.features[index].name),
                                        feature: group.features[index],
                                        scale: scale
                                    )
                                } else {
                                    // Empty placeholder to maintain grid structure
                                    Rectangle()
                                        .fill(Color.clear)
                                        .frame(
                                            width: ViewConstants.width * scale,
                                            height: ViewConstants.height * scale
                                        )
                                }
                            }
                        }
                    }
                }
                .frame(width: arrangement.contentSize.width, height: arrangement.contentSize.height, alignment: .topLeading)
                .padding(.horizontal, groupPadding)
                .padding(.bottom, groupPadding)
            }
        }
        .frame(width: arrangement.totalSize.width, height: arrangement.totalSize.height, alignment: .topLeading)
        .offset(x: position.minX, y: position.minY)
    }
}

struct OptimalLayoutStatsView: View {
    let layoutResult: OptimalLayoutResult
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Optimal Layout Statistics")
                .font(.headline)
            
            HStack {
                Text("Scale:")
                Spacer()
                Text("\(layoutResult.scale, specifier: "%.3f")")
            }
            
            HStack {
                Text("Efficiency:")
                Spacer()
                Text("\(layoutResult.efficiency, specifier: "%.1f")%")
            }
            
            HStack {
                Text("Utilization:")
                Spacer()
                Text("\(layoutResult.utilization, specifier: "%.1f")%")
            }
            
            HStack {
                Text("Total Rows:")
                Spacer()
                Text("\(layoutResult.totalRows)")
            }
            
            Text("Group Layouts:")
                .font(.subheadline)
                .padding(.top, 4)
            
            ForEach(Array(layoutResult.groups.enumerated()), id: \.element.id) { index, group in
                if let arrangement = group.arrangement {
                    HStack {
                        Text("Group \(index + 1):")
                        Spacer()
                        Text("\(arrangement.columns)×\(arrangement.rows) (\(group.features.count) features)")
                            .font(.caption)
                    }
                }
            }
        }
        .padding()
        .background(Color.green.opacity(0.1))
        .cornerRadius(8)
        .shadow(radius: 2)
    }
}