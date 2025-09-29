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




    static func computeLayout(containerSize: CGSize, groups: [ParkingLotFitGroupInput]) -> ParkingLotFitLayout? {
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

        return bestLayout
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




}
