import SwiftUI

struct FeatureBoxView: View {
    @Binding var featureName: String
    @ObservedObject var feature: Feature
    var scale: CGFloat = 1.0

    private var currentProgress: Progress? {
        feature.progress
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/yy"
        return formatter
    }()

    var body: some View {
        let boxWidth = ViewConstants.width * scale
        let boxHeight = ViewConstants.height * scale
        let textPadding = 10 * scale
        let titleFont = Font.system(size: 16 * scale, weight: .semibold)
        let dateFont = Font.system(size: 12 * scale, weight: .bold)
        let maxTextHeight = 155 * scale
        let dateHeight = 30 * scale
        let cornerRadius = ViewConstants.cornerRadius * scale
        let borderWidth = ViewConstants.borderWidth * scale

        VStack(spacing: 0) {
            TextEditor(text: $featureName)
                .font(titleFont)
                .foregroundColor(.black)
                .padding(textPadding)
                .background(Color.clear)
                .cornerRadius(cornerRadius)
                .multilineTextAlignment(.center)
                .scrollContentBackground(.hidden)
                .frame(maxHeight: maxTextHeight)

            FeatureProgressView(progress: currentProgress, scale: scale)

            Text(Self.dateFormatter.string(from: feature.dueDate))
                .font(dateFont)
                .foregroundColor(.black)
                .frame(height: dateHeight)

            Spacer()
        }
        .background(backgroundColor)
        .border(Color.black, width: borderWidth)
        .cornerRadius(cornerRadius)
        .frame(width: boxWidth, height: boxHeight)
        .contentShape(Rectangle())
    }

    private var backgroundColor: Color {
        guard let progress = currentProgress else {
            return Color(red: 0.68, green: 0.85, blue: 0.90) // Default blue
        }

        if progress.milestones != nil && (progress.completed == progress.milestones!.reduce(0) { $0 + ($1.definition?.effort ?? 0) }) {
            return Color(red: 0.70, green: 0.90, blue: 0.70) // Green - 100% complete
        } else if feature.isPastDue {
            return Color(red: 0.98, green: 0.70, blue: 0.70) // Red - overdue
        } else if progress.completed == 0 {
            return Color.white // White - 0% complete and not overdue
        } else {
            return Color(red: 0.68, green: 0.85, blue: 0.90) // Blue - in progress
        }
    }
}
