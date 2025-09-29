import Foundation
import CoreGraphics

struct ParkingLotFitGroupInput {
    let title: String
    let features: [Feature]
}

struct ParkingLotFitLayout {
    struct Row: Identifiable {
        let id: UUID
        let groups: [Group]
        let height: CGFloat
    }

    struct Group: Identifiable {
        let id: UUID
        let title: String
        let featureRows: [[Feature]]
        let size: CGSize
    }

    let scale: CGFloat
    let cardSize: CGSize
    let spacing: CGFloat
    let groupSpacing: CGFloat
    let rowSpacing: CGFloat
    let padding: CGFloat
    let headerHeight: CGFloat
    let sectionSpacing: CGFloat
    let horizontalMargin: CGFloat
    let verticalMargin: CGFloat
    let rows: [Row]
    // Actual usable content width (after margins) for accurate utilization metrics
    let availableContentWidth: CGFloat
}

enum ParkingLotFitPlanner {
    private static let baseCardSize = CGSize(width: ViewConstants.width, height: ViewConstants.height)
    private static let baseSpacing: CGFloat = 12
    private static let basePadding: CGFloat = 12
    private static let baseGroupSpacing: CGFloat = 20
    private static let baseRowSpacing: CGFloat = 20
    private static let baseHeaderHeight: CGFloat = 32
    private static let baseSectionSpacing: CGFloat = 8
    private static let maxScale: CGFloat = 4.0
    private static let minScale: CGFloat = 0.5
    private static let adaptiveMinScale: CGFloat = 0.1
    private static let treemapMinScale: CGFloat = 0.15

    // Backward-compatible convenience retaining previous call sites (defaults to gap fill mode)
    static func computeLayout(containerSize: CGSize, groups: [ParkingLotFitGroupInput]) -> ParkingLotFitLayout? {
        return computeLayout(containerSize: containerSize, groups: groups, mode: .stableGapFill)
    }

    static func computeLayout(containerSize: CGSize, groups: [ParkingLotFitGroupInput], mode: UIState.ParkingLotPackingMode) -> ParkingLotFitLayout? {
        guard !groups.isEmpty else { return nil }

        let horizontalMargin: CGFloat = 40
        let verticalMargin: CGFloat = 40
        let availableWidth = max(containerSize.width - horizontalMargin, 200)
        let availableHeight = max(containerSize.height - verticalMargin, 200)

        // First attempt: existing row-based packing with global uniform scaling (order preserved always).
        var low = minScale
        var high = maxScale
        var bestLayout: ParkingLotFitLayout? = nil

        for _ in 0..<24 {
            let mid = (low + high) / 2
            if let layout = layout(for: mid,
                                   groups: groups,
                                   availableWidth: availableWidth,
                                   availableHeight: availableHeight,
                                   horizontalMargin: horizontalMargin,
                                   verticalMargin: verticalMargin) {
                bestLayout = layout
                low = mid
            } else {
                high = mid
            }
        }

        if let baseLayout = bestLayout {
            let availableWidthForRows = availableWidth
            func rowUtilization(_ row: ParkingLotFitLayout.Row, spacing: CGFloat) -> CGFloat {
                let groupsTotal = row.groups.reduce(CGFloat(0)) { $0 + $1.size.width }
                let spacings = CGFloat(max(row.groups.count - 1, 0)) * spacing
                return min(1.0, (groupsTotal + spacings) / availableWidthForRows)
            }
            let utilizations = baseLayout.rows.map { rowUtilization($0, spacing: baseLayout.groupSpacing) }
            let minUtil = utilizations.min() ?? 1.0
            let avgUtil = utilizations.reduce(0, +) / CGFloat(max(utilizations.count, 1))

            var candidate = baseLayout
            // Slightly lower triggers for stable gap fill so it stays conservative; dense fill tries harder.
            let utilTrigger: CGFloat = (mode == .denseFill) ? 0.96 : 0.925
            let avgTrigger: CGFloat = (mode == .denseFill) ? 0.94 : 0.885
            let shouldAttemptAdaptive = mode == .fullReorder || mode == .denseFill || minUtil < utilTrigger || avgUtil < avgTrigger
            if shouldAttemptAdaptive,
               let adaptive = adaptiveShelfLayout(containerSize: containerSize,
                                                  groups: groups,
                                                  horizontalMargin: horizontalMargin,
                                                  verticalMargin: verticalMargin,
                                                  mode: mode) {
                func utilStats(_ layout: ParkingLotFitLayout) -> CGFloat {
                    let aUtils = layout.rows.map { rowUtilization($0, spacing: layout.groupSpacing) }
                    let aAvg = aUtils.reduce(0,+)/CGFloat(max(aUtils.count,1))
                    return aAvg
                }
                let adaptiveAvg = utilStats(adaptive)
                if adaptive.scale > baseLayout.scale {
                    candidate = adaptive
                } else if adaptive.scale >= baseLayout.scale * 0.985 && (adaptiveAvg > avgUtil + 0.02 || adaptive.rows.count < baseLayout.rows.count) {
                    candidate = adaptive
                }
            }
            return candidate
        }

        // Fallback: Recursive squarified treemap (order independent). We do not vary by mode here because treemap ignores ordering anyway.
        if let treemap = treemapLayout(containerSize: containerSize,
                                       groups: groups,
                                       horizontalMargin: horizontalMargin,
                                       verticalMargin: verticalMargin) {
            return treemap
        }
        // Final fallback: adaptive shelf packing treating groups as resizable rectangles aiming for squarish aspect; incorporates mode-specific behavior.
        return adaptiveShelfLayout(containerSize: containerSize,
                                   groups: groups,
                                   horizontalMargin: horizontalMargin,
                                   verticalMargin: verticalMargin,
                                   mode: mode)
    }

    private static func layout(
        for scale: CGFloat,
        groups: [ParkingLotFitGroupInput],
        availableWidth: CGFloat,
        availableHeight: CGFloat,
        horizontalMargin: CGFloat,
        verticalMargin: CGFloat
    ) -> ParkingLotFitLayout? {
        let cardWidth = baseCardSize.width * scale
        let cardHeight = baseCardSize.height * scale
        let spacing = baseSpacing * scale
        let padding = basePadding * scale
        let groupSpacing = baseGroupSpacing * scale
        let rowSpacing = baseRowSpacing * scale
        let headerHeight = baseHeaderHeight * scale
        let sectionSpacing = baseSectionSpacing * scale

        let maxColumns = max(1, Int((availableWidth + spacing) / (cardWidth + spacing)))
        if maxColumns == 0 { return nil }

        var rows: [ParkingLotFitLayout.Row] = []
        var currentGroups: [ParkingLotFitLayout.Group] = []
        var currentRowWidth: CGFloat = 0
        var currentRowHeight: CGFloat = 0

        for group in groups {
            let featureCount = group.features.count
            let columns = min(maxColumns, max(1, featureCount))
            let rowsNeeded = Int(ceil(Double(featureCount) / Double(columns)))

            let featureRows = stride(from: 0, to: featureCount, by: columns).map { start -> [Feature] in
                let end = min(start + columns, featureCount)
                return Array(group.features[start..<end])
            }

            let gridWidth = CGFloat(columns) * cardWidth + CGFloat(max(columns - 1, 0)) * spacing
            let groupWidth = min(availableWidth, gridWidth + padding * 2)
            let groupHeight = headerHeight + padding * 2 + CGFloat(rowsNeeded) * cardHeight + CGFloat(max(rowsNeeded - 1, 0)) * sectionSpacing

            let layoutGroup = ParkingLotFitLayout.Group(
                id: UUID(),
                title: group.title,
                featureRows: featureRows,
                size: CGSize(width: groupWidth, height: groupHeight)
            )

            let widthWithSpacing = currentGroups.isEmpty ? groupWidth : currentRowWidth + groupSpacing + groupWidth
            if widthWithSpacing > availableWidth && !currentGroups.isEmpty {
                rows.append(ParkingLotFitLayout.Row(id: UUID(), groups: currentGroups, height: currentRowHeight))
                currentGroups = [layoutGroup]
                currentRowWidth = groupWidth
                currentRowHeight = groupHeight
            } else {
                currentGroups.append(layoutGroup)
                currentRowWidth = currentGroups.count == 1 ? groupWidth : currentRowWidth + groupSpacing + groupWidth
                currentRowHeight = max(currentRowHeight, groupHeight)
            }
        }

        if !currentGroups.isEmpty {
            rows.append(ParkingLotFitLayout.Row(id: UUID(), groups: currentGroups, height: currentRowHeight))
        }

        let totalHeight = rows.reduce(0) { $0 + $1.height } + rowSpacing * CGFloat(max(rows.count - 1, 0)) + verticalMargin
        if totalHeight > availableHeight + verticalMargin { return nil }

        return ParkingLotFitLayout(
            scale: scale,
            cardSize: CGSize(width: cardWidth, height: cardHeight),
            spacing: spacing,
            groupSpacing: groupSpacing,
            rowSpacing: rowSpacing,
            padding: padding,
            headerHeight: headerHeight,
            sectionSpacing: sectionSpacing,
            horizontalMargin: horizontalMargin,
            verticalMargin: verticalMargin,
            rows: rows,
            availableContentWidth: availableWidth
        )
    }

    // MARK: - Treemap Fallback
    // Squarified treemap fallback when row-based packing cannot fit all groups.
    /**
     Treemap fallback uses a recursive squarified treemap algorithm (Bruls, Huizing, van Wijk 2000) adapted:
     - Weight: feature count per activity group
     - Recursively partitions the remaining rectangular space to optimize aspect ratios
     - After region assignment, performs a binary search over a uniform card scale (down to treemapMinScale)
       to pack a simple grid inside each region.
     */
    private static func treemapLayout(
        containerSize: CGSize,
        groups: [ParkingLotFitGroupInput],
        horizontalMargin: CGFloat,
        verticalMargin: CGFloat
    ) -> ParkingLotFitLayout? {
        let contentWidth = max(containerSize.width - horizontalMargin, 200)
        let contentHeight = max(containerSize.height - verticalMargin, 200)
        guard contentWidth > 0, contentHeight > 0 else { return nil }

        let weights = groups.map { max($0.features.count, 1) }
        let totalWeight = weights.reduce(0,+)
        if totalWeight == 0 { return nil }

        struct Rect { var x: CGFloat; var y: CGFloat; var w: CGFloat; var h: CGFloat }
        var rects: [Rect] = []

        func squarify(_ slice: ArraySlice<Int>, in rect: Rect) {
            if slice.isEmpty { return }
            if slice.count == 1 { rects.append(rect); return }
            let total = slice.map { weights[$0] }.reduce(0,+)
            var row: [Int] = []
            var remaining = slice
            var bestRow: [Int] = []
            var bestWorst: CGFloat = .infinity
            let horizontalSplit = rect.w >= rect.h
            while let first = remaining.first {
                row.append(first)
                let rowWeight = row.map { weights[$0] }.reduce(0,+)
                let _ = rowWeight // Silence unused variable warning
                let areaScale = (rect.w * rect.h) / CGFloat(total)
                let length = horizontalSplit ? rect.h : rect.w
                let areas = row.map { CGFloat(weights[$0]) * areaScale }
                var worst: CGFloat = 0
                for area in areas {
                    let other = area / length
                    let aspect = max(length / other, other / length)
                    worst = max(worst, aspect)
                }
                if worst < bestWorst { bestWorst = worst; bestRow = row; remaining = remaining.dropFirst() } else { break }
            }
            let used = bestRow
            let usedWeight = used.map { weights[$0] }.reduce(0,+)
            let usedFraction = CGFloat(usedWeight) / CGFloat(total)
            if horizontalSplit {
                let rowHeight = rect.h * usedFraction
                var xCursor = rect.x
                for idx in used {
                    let frac = CGFloat(weights[idx]) / CGFloat(usedWeight)
                    let w = rect.w * frac
                    rects.append(Rect(x: xCursor, y: rect.y, w: w, h: rowHeight))
                    xCursor += w
                }
                let remainingRect = Rect(x: rect.x, y: rect.y + rowHeight, w: rect.w, h: rect.h - rowHeight)
                if !remaining.isEmpty && remainingRect.w > 4 && remainingRect.h > 4 { squarify(remaining, in: remainingRect) }
            } else {
                let colWidth = rect.w * usedFraction
                var yCursor = rect.y
                for idx in used {
                    let frac = CGFloat(weights[idx]) / CGFloat(usedWeight)
                    let h = rect.h * frac
                    rects.append(Rect(x: rect.x, y: yCursor, w: colWidth, h: h))
                    yCursor += h
                }
                let remainingRect = Rect(x: rect.x + colWidth, y: rect.y, w: rect.w - colWidth, h: rect.h)
                if !remaining.isEmpty && remainingRect.w > 4 && remainingRect.h > 4 { squarify(remaining, in: remainingRect) }
            }
        }

        squarify(Array(groups.indices)[...], in: Rect(x: 0, y: 0, w: contentWidth, h: contentHeight))
        if rects.count != groups.count { return nil }

        var low = treemapMinScale
        var high = maxScale
        var feasible: CGFloat = low
        func fits(scale: CGFloat) -> Bool {
            let cardW = baseCardSize.width * scale
            let cardH = baseCardSize.height * scale
            let spacing = baseSpacing * scale
            let padding = basePadding * scale
            let header = baseHeaderHeight * scale
            let sectionSpacing = baseSectionSpacing * scale
            for (i, g) in groups.enumerated() {
                let r = rects[i]
                let innerW = r.w - padding * 2
                let innerH = r.h - padding * 2 - header
                if innerW <= 0 || innerH <= 0 { return false }
                let cols = max(1, Int((innerW + spacing) / (cardW + spacing)))
                let neededRows = Int(ceil(Double(max(g.features.count,1)) / Double(cols)))
                let totalHeight = CGFloat(neededRows) * cardH + CGFloat(max(neededRows - 1,0)) * sectionSpacing
                if totalHeight > innerH { return false }
            }
            return true
        }
        for _ in 0..<24 {
            let mid = (low + high)/2
            if fits(scale: mid) { feasible = mid; low = mid } else { high = mid }
        }
        guard fits(scale: feasible) else { return nil }

        let scale = feasible
        let cardWidth = baseCardSize.width * scale
        let cardHeight = baseCardSize.height * scale
        let spacing = baseSpacing * scale
        let padding = basePadding * scale
        let groupSpacing = baseGroupSpacing * scale
        let rowSpacing = baseRowSpacing * scale
        let headerHeight = baseHeaderHeight * scale
        let sectionSpacing = baseSectionSpacing * scale

        struct Temp { let group: ParkingLotFitLayout.Group; let rect: Rect }
        var temps: [Temp] = []
        for (i, g) in groups.enumerated() {
            let r = rects[i]
            let innerW = r.w - padding * 2
            let cols = max(1, Int((innerW + spacing) / (cardWidth + spacing)))
            let features = g.features
            let featureRows: [[Feature]] = stride(from: 0, to: features.count, by: cols).map { start in
                Array(features[start..<min(start+cols, features.count)])
            }
            let layoutGroup = ParkingLotFitLayout.Group(id: UUID(), title: g.title, featureRows: featureRows, size: CGSize(width: r.w, height: r.h))
            temps.append(Temp(group: layoutGroup, rect: r))
        }

        temps.sort { ($0.rect.y, $0.rect.x) < ($1.rect.y, $1.rect.x) }
        var rows: [ParkingLotFitLayout.Row] = []
        var current: [ParkingLotFitLayout.Group] = []
        var currentRange: ClosedRange<CGFloat>? = nil
        for t in temps {
            let yR = t.rect.y...(t.rect.y + t.rect.h)
            if let existing = currentRange, yR.overlaps(existing) == false {
                rows.append(ParkingLotFitLayout.Row(id: UUID(), groups: current, height: existing.upperBound - existing.lowerBound))
                current = [t.group]
                currentRange = yR
            } else {
                current.append(t.group)
                if let existing = currentRange {
                    currentRange = min(existing.lowerBound, yR.lowerBound)...max(existing.upperBound, yR.upperBound)
                } else { currentRange = yR }
            }
        }
        if let rng = currentRange, !current.isEmpty {
            rows.append(ParkingLotFitLayout.Row(id: UUID(), groups: current, height: rng.upperBound - rng.lowerBound))
        }

        return ParkingLotFitLayout(
            scale: scale,
            cardSize: CGSize(width: cardWidth, height: cardHeight),
            spacing: spacing,
            groupSpacing: groupSpacing,
            rowSpacing: rowSpacing,
            padding: padding,
            headerHeight: headerHeight,
            sectionSpacing: sectionSpacing,
            horizontalMargin: horizontalMargin,
            verticalMargin: verticalMargin,
            rows: rows,
            availableContentWidth: contentWidth
        )
    }

    // MARK: - Adaptive Shelf Packing Fallback
    private static func adaptiveShelfLayout(
        containerSize: CGSize,
        groups: [ParkingLotFitGroupInput],
        horizontalMargin: CGFloat,
        verticalMargin: CGFloat,
        mode: UIState.ParkingLotPackingMode
    ) -> ParkingLotFitLayout? {
        let availableWidth = max(containerSize.width - horizontalMargin, 200)
        let availableHeight = max(containerSize.height - verticalMargin, 200)
        struct TempGroup { let index: Int; let featureCount: Int }
        let temp = groups.enumerated().map { TempGroup(index: $0.offset, featureCount: max($0.element.features.count,1)) }
        // Pre-compute a shape (cols,rows) per group favoring near-square aspect.
        struct Shape { let cols: Int; let rows: Int }
        var shapes: [Shape] = []
        for g in temp { // Try limited columns 1...20
            var best: Shape = Shape(cols: 1, rows: g.featureCount)
            var bestScore = CGFloat.greatestFiniteMagnitude
            let maxCols = min(20, g.featureCount)
            for c in 1...maxCols {
                let r = Int(ceil(Double(g.featureCount)/Double(c)))
                let aspect = CGFloat(c)/CGFloat(r)
                let score = abs(aspect - 1.0)
                if score < bestScore { bestScore = score; best = Shape(cols: c, rows: r) }
            }
            shapes.append(best)
        }

        // Binary search scale (card size) at shelf level.
        var low = adaptiveMinScale
        var high = maxScale
        var feasibleScale = low

        func fits(scale: CGFloat) -> Bool {
            let cardW = baseCardSize.width * scale
            let cardH = baseCardSize.height * scale
            let spacing = baseSpacing * scale
            let padding = basePadding * scale
            let header = baseHeaderHeight * scale
            let groupSpacing = baseGroupSpacing * scale
            let rowSpacing = baseRowSpacing * scale
            var currentY: CGFloat = 0
            var shelfHeight: CGFloat = 0
            var shelfWidth: CGFloat = 0
            for (i, g) in temp.enumerated() {
                let shape = shapes[i]
                let groupW = CGFloat(shape.cols) * cardW + CGFloat(max(shape.cols-1,0)) * spacing + padding*2
                let featureRows = shape.rows
                let innerFeatureHeight = CGFloat(featureRows) * cardH + CGFloat(max(featureRows-1,0)) * baseSectionSpacing * scale
                let groupH = header + innerFeatureHeight + padding*2
                if shelfWidth == 0 || shelfWidth + groupSpacing + groupW <= availableWidth { // place on shelf
                    shelfWidth = shelfWidth == 0 ? groupW : shelfWidth + groupSpacing + groupW
                    shelfHeight = max(shelfHeight, groupH)
                } else { // new shelf
                    currentY += shelfHeight + rowSpacing
                    if currentY + groupH > availableHeight { return false }
                    shelfWidth = groupW
                    shelfHeight = groupH
                }
            }
            return currentY + shelfHeight <= availableHeight
        }

        for _ in 0..<24 { let mid = (low+high)/2; if fits(scale: mid) { feasibleScale = mid; low = mid } else { high = mid } }
        guard fits(scale: feasibleScale) else { return nil }
        let scale = feasibleScale
        let cardW = baseCardSize.width * scale
        let cardH = baseCardSize.height * scale
        let spacing = baseSpacing * scale
        let padding = basePadding * scale
        let header = baseHeaderHeight * scale
        let groupSpacing = baseGroupSpacing * scale
        let rowSpacing = baseRowSpacing * scale
        let sectionSpacing = baseSectionSpacing * scale

        // First pass: build shelves with initial near-square shapes (order preserved initially)
        struct Shelf { var groups: [ParkingLotFitLayout.Group]; var height: CGFloat; var metas: [OriginalMeta] }
        struct OriginalMeta { let index: Int; let featureCount: Int; let baseCols: Int }
        var shelves: [Shelf] = []
        var buildingGroups: [ParkingLotFitLayout.Group] = []
        var buildingMetas: [OriginalMeta] = []
        var shelfHeight: CGFloat = 0
        var shelfWidth: CGFloat = 0

        func flushShelf() {
            if !buildingGroups.isEmpty {
                shelves.append(Shelf(groups: buildingGroups, height: shelfHeight, metas: buildingMetas))
                buildingGroups = []
                buildingMetas = []
                shelfHeight = 0
                shelfWidth = 0
            }
        }

        for (i,g) in temp.enumerated() {
            let shape = shapes[i]
            let groupW = CGFloat(shape.cols) * cardW + CGFloat(max(shape.cols-1,0)) * spacing + padding*2
            let featureCount = groups[g.index].features.count
            let featureRowsCount = Int(ceil(Double(featureCount)/Double(shape.cols)))
            let featureRows: [[Feature]] = stride(from: 0, to: featureCount, by: shape.cols).map { start in
                Array(groups[g.index].features[start..<min(start+shape.cols, featureCount)])
            }
            let innerFeatureHeight = CGFloat(featureRowsCount) * cardH + CGFloat(max(featureRowsCount-1,0))*sectionSpacing
            let groupH = header + innerFeatureHeight + padding*2
            if shelfWidth == 0 || shelfWidth + groupSpacing + groupW <= availableWidth {
                let layoutGroup = ParkingLotFitLayout.Group(id: UUID(), title: groups[g.index].title, featureRows: featureRows, size: CGSize(width: groupW, height: groupH))
                buildingGroups.append(layoutGroup)
                buildingMetas.append(OriginalMeta(index: g.index, featureCount: featureCount, baseCols: shape.cols))
                shelfWidth = shelfWidth == 0 ? groupW : shelfWidth + groupSpacing + groupW
                shelfHeight = max(shelfHeight, groupH)
            } else {
                flushShelf()
                let layoutGroup = ParkingLotFitLayout.Group(id: UUID(), title: groups[g.index].title, featureRows: featureRows, size: CGSize(width: groupW, height: groupH))
                buildingGroups.append(layoutGroup)
                buildingMetas.append(OriginalMeta(index: g.index, featureCount: featureCount, baseCols: shape.cols))
                shelfWidth = groupW
                shelfHeight = groupH
            }
        }
        flushShelf()

        // Mode-specific adjustments
        switch mode {
        case .optimal:
            // Optimal mode uses the new OptimalParkingLotLayoutCalculator
            // This case should not be reached as optimal mode is handled separately
            break
        case .fullReorder:
            // Global reorder by descending feature count, then rebuild shelves with simple greedy fit.
            let indexed = groups.enumerated().map { ($0.offset, $0.element.features.count) }.sorted { $0.1 > $1.1 }
            var reorderedShelves: [Shelf] = []
            var currentGroups: [ParkingLotFitLayout.Group] = []
            var currentMetas: [OriginalMeta] = []
            var currentWidth: CGFloat = 0
            var currentHeight: CGFloat = 0
            for (idx, _) in indexed {
                let featCount = groups[idx].features.count
                var bestCols = 1
                var bestScore = CGFloat.greatestFiniteMagnitude
                let maxCols = min(20, max(1, featCount))
                for c in 1...maxCols {
                    let r = Int(ceil(Double(featCount)/Double(c)))
                    let aspect = CGFloat(c)/CGFloat(r)
                    let score = abs(aspect - 1.0)
                    if score < bestScore { bestScore = score; bestCols = c }
                }
                let rowsNeeded = Int(ceil(Double(featCount)/Double(bestCols)))
                let featureRows: [[Feature]] = stride(from: 0, to: featCount, by: bestCols).map { start in
                    Array(groups[idx].features[start..<min(start+bestCols, featCount)])
                }
                let groupW = CGFloat(bestCols) * cardW + CGFloat(max(bestCols-1,0))*spacing + padding*2
                let innerHeight = CGFloat(rowsNeeded)*cardH + CGFloat(max(rowsNeeded-1,0))*sectionSpacing
                let groupH = header + innerHeight + padding*2
                if currentGroups.isEmpty || currentWidth + groupSpacing + groupW <= availableWidth {
                    let lg = ParkingLotFitLayout.Group(id: UUID(), title: groups[idx].title, featureRows: featureRows, size: CGSize(width: groupW, height: groupH))
                    currentGroups.append(lg)
                    currentMetas.append(OriginalMeta(index: idx, featureCount: featCount, baseCols: bestCols))
                    currentWidth = currentWidth == 0 ? groupW : currentWidth + groupSpacing + groupW
                    currentHeight = max(currentHeight, groupH)
                } else {
                    reorderedShelves.append(Shelf(groups: currentGroups, height: currentHeight, metas: currentMetas))
                    currentGroups = []
                    currentMetas = []
                    currentWidth = 0
                    currentHeight = 0
                    let lg = ParkingLotFitLayout.Group(id: UUID(), title: groups[idx].title, featureRows: featureRows, size: CGSize(width: groupW, height: groupH))
                    currentGroups.append(lg)
                    currentMetas.append(OriginalMeta(index: idx, featureCount: featCount, baseCols: bestCols))
                    currentWidth = groupW
                    currentHeight = groupH
                }
            }
            if !currentGroups.isEmpty { reorderedShelves.append(Shelf(groups: currentGroups, height: currentHeight, metas: currentMetas)) }
            shelves = reorderedShelves
        case .denseFill:
            // Existing pulling + intra-shelf expansion logic retained for dense fill only.
            let lookaheadShelves = 8
            let lookaheadGroupsPerShelf = 7
            var removals: Set<UUID> = []
            for i in 0..<shelves.count {
                let usedWidth = shelves[i].groups.reduce(CGFloat(0)) { partial, g in
                    partial == 0 ? g.size.width : partial + groupSpacing + g.size.width
                }
                var freeWidth = availableWidth - usedWidth
                if freeWidth <= (cardW + padding*2) * 0.9 { continue }
                var appended: [ParkingLotFitLayout.Group] = []
                var appendedMetas: [OriginalMeta] = []
                outer: for futureIndex in (i+1)..<min(shelves.count, i+1+lookaheadShelves) {
                    if freeWidth <= (cardW + padding*2) * 0.9 { break }
                    let futureShelf = shelves[futureIndex]
                    if futureShelf.groups.isEmpty { continue }
                    var takenFromShelf = 0
                    for g in futureShelf.groups {
                        if takenFromShelf >= lookaheadGroupsPerShelf { break }
                        if removals.contains(g.id) { continue }
                        let currentBase = shelves[i].groups.reduce(CGFloat(0)) { $0 == 0 ? $1.size.width : $0 + groupSpacing + $1.size.width } + (appended.isEmpty ? 0 : groupSpacing + appended.reduce(CGFloat(0)) { $0 + $1.size.width })
                        let projectedWidth = currentBase + (currentBase == 0 ? g.size.width : groupSpacing + g.size.width)
                        if projectedWidth <= availableWidth {
                            appended.append(g)
                            let featureCount = g.featureRows.flatMap { $0 }.count
                            let baseCols = g.featureRows.first?.count ?? 1
                            appendedMetas.append(OriginalMeta(index: 0, featureCount: featureCount, baseCols: baseCols))
                            removals.insert(g.id)
                            freeWidth = availableWidth - projectedWidth
                            takenFromShelf += 1
                        } else {
                            continue outer
                        }
                    }
                }
                if !appended.isEmpty {
                    shelves[i].groups.append(contentsOf: appended)
                    shelves[i].height = shelves[i].groups.reduce(CGFloat(0)) { max($0, $1.size.height) }
                    shelves[i].metas.append(contentsOf: appendedMetas)
                }
                // In denseFill mode attempt intra-shelf expansion using free width after pulling.
                var passCount = 0
                var improved = true
                while improved && passCount < 4 { // allow a few refinement passes
                    passCount += 1
                    improved = false
                    let baseWidth = shelves[i].groups.reduce(CGFloat(0)) { $0 == 0 ? $1.size.width : $0 + groupSpacing + $1.size.width }
                    let currentFree = availableWidth - baseWidth
                    if currentFree < (cardW * 0.55) { break }
                    for (gIdx, g) in shelves[i].groups.enumerated() {
                        let flatFeatures = g.featureRows.flatMap { $0 }
                        guard flatFeatures.count > 2 else { continue }
                        let currentCols = g.featureRows.first?.count ?? 1
                        let currentRows = g.featureRows.count
                        let newCols = currentCols + 1
                        let newRows = Int(ceil(Double(flatFeatures.count)/Double(newCols)))
                        if newRows > currentRows { continue }
                        let newWidth = CGFloat(newCols) * cardW + CGFloat(max(newCols-1,0))*spacing + padding*2
                        let widthDelta = newWidth - g.size.width
                        if widthDelta <= 0 || widthDelta > currentFree { continue }
                        let newFeatureRows: [[Feature]] = stride(from: 0, to: flatFeatures.count, by: newCols).map { start in
                            Array(flatFeatures[start..<min(start+newCols, flatFeatures.count)])
                        }
                        let newInnerHeight = CGFloat(newFeatureRows.count)*cardH + CGFloat(max(newFeatureRows.count-1,0))*sectionSpacing
                        let newHeight = header + newInnerHeight + padding*2
                        if newHeight > shelves[i].height * 1.07 { continue }
                        let newGroup = ParkingLotFitLayout.Group(id: g.id, title: g.title, featureRows: newFeatureRows, size: CGSize(width: newWidth, height: newHeight))
                        shelves[i].groups[gIdx] = newGroup
                        shelves[i].height = max(shelves[i].height, newHeight)
                        improved = true
                        break
                    }
                }
            }
            if !removals.isEmpty {
                for idx in 0..<shelves.count {
                    if idx == 0 { continue }
                    var kept: [ParkingLotFitLayout.Group] = []
                    var keptMetas: [OriginalMeta] = []
                    for (gIdx, g) in shelves[idx].groups.enumerated() {
                        if removals.contains(g.id) { continue }
                        kept.append(g)
                        if gIdx < shelves[idx].metas.count { keptMetas.append(shelves[idx].metas[gIdx]) }
                    }
                    shelves[idx].groups = kept
                    shelves[idx].metas = keptMetas
                    shelves[idx].height = kept.reduce(CGFloat(0)) { max($0, $1.size.height) }
                }
                shelves.removeAll { $0.groups.isEmpty }
            }
        case .stableGapFill:
            // Intentionally do nothing: pure first-pass shelves preserve order and shapes.
            break
        }

        // Uniformization pass per shelf (after mode-specific modifications)
        var finalRows: [ParkingLotFitLayout.Row] = []
        for shelf in shelves {
            let metas = shelf.metas.isEmpty ? shelf.groups.enumerated().map { OriginalMeta(index: $0.offset, featureCount: $0.element.featureRows.flatMap { $0 }.count, baseCols: $0.element.featureRows.first?.count ?? 1) } : shelf.metas
            let rowCounts: [Int] = metas.map { meta in
                let cols = meta.baseCols
                return Int(ceil(Double(meta.featureCount)/Double(max(cols,1))))
            }
            let maxExistingRows = rowCounts.max() ?? 1
            let largestGroup = metas.map { $0.featureCount }.max() ?? 1
            let heuristicCap = Int(ceil(sqrt(Double(largestGroup)) * 1.5))
            let targetRows = min(maxExistingRows, max(1, heuristicCap))

            var newGroups: [ParkingLotFitLayout.Group] = []
            var shelfWidthUnified: CGFloat = 0
            var unifiedHeight: CGFloat = 0
            for meta in metas {
                let cols = Int(ceil(Double(meta.featureCount)/Double(targetRows)))
                let featureCount = meta.featureCount
                let featureRowsCount = targetRows
                let featureRows: [[Feature]] = stride(from: 0, to: featureCount, by: cols).map { start in
                    Array(groups[meta.index].features[start..<min(start+cols, featureCount)])
                }
                let groupW = CGFloat(cols) * cardW + CGFloat(max(cols-1,0))*spacing + padding*2
                let innerFeatureHeight = CGFloat(featureRowsCount) * cardH + CGFloat(max(featureRowsCount-1,0))*sectionSpacing
                let groupH = header + innerFeatureHeight + padding*2
                let layoutGroup = ParkingLotFitLayout.Group(id: UUID(), title: groups[meta.index].title, featureRows: featureRows, size: CGSize(width: groupW, height: groupH))
                newGroups.append(layoutGroup)
                shelfWidthUnified = shelfWidthUnified == 0 ? groupW : shelfWidthUnified + groupSpacing + groupW
                unifiedHeight = max(unifiedHeight, groupH)
            }
            if shelfWidthUnified <= availableWidth {
                finalRows.append(ParkingLotFitLayout.Row(id: UUID(), groups: newGroups, height: unifiedHeight))
            } else {
                finalRows.append(ParkingLotFitLayout.Row(id: UUID(), groups: shelf.groups, height: shelf.height))
            }
        }

        return ParkingLotFitLayout(
            scale: scale,
            cardSize: CGSize(width: cardW, height: cardH),
            spacing: spacing,
            groupSpacing: groupSpacing,
            rowSpacing: rowSpacing,
            padding: padding,
            headerHeight: header,
            sectionSpacing: sectionSpacing,
            horizontalMargin: horizontalMargin,
            verticalMargin: verticalMargin,
            rows: finalRows,
            availableContentWidth: availableWidth
        )
    }
}
