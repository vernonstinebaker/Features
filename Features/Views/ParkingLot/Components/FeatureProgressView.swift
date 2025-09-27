import SwiftUI

struct FeatureProgressView: View {
    let progress: Progress?
    @EnvironmentObject var document: FeaturesDocument
    var scale: CGFloat = 1.0

    private var percentageText: String {
        guard let progress = progress, let milestones = progress.milestones, !milestones.isEmpty else {
           return "0%"
        }
        let totalEffort = milestones.reduce(0, { $0 + ($1.definition?.effort ?? 0)})
        
        guard totalEffort > 0 else {
            return "0%"
        }
        return "\(Int((Double(progress.completed) / Double(totalEffort)) * 100))%"
    }

    var body: some View {
        let barHeight = ViewConstants.progressBarHeight * scale
        let cornerRadius = ViewConstants.cornerRadius * scale
        let strokeWidth: CGFloat = 0.5 * scale
        let fontSize: CGFloat = 12 * scale

        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.white)
                    .frame(height: barHeight)

                Rectangle()
                    .fill(Color.yellow.opacity(0.5))
                    .frame(
                        width: geometry.size.width * (progress != nil && progress!.milestones != nil && !progress!.milestones!.isEmpty ? CGFloat(Double(progress!.completed) / Double(progress!.milestones!.reduce(0, { $0 + ($1.definition?.effort ?? 0) }))) : 0),
                        height: barHeight
                    )

                Text(percentageText)
                    .frame(
                        width: geometry.size.width,
                        height: barHeight,
                        alignment: .center
                    )
                    .font(.system(size: fontSize))
                    .bold()
                    .foregroundColor(.black)
            }
            .frame(height: barHeight)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.black, lineWidth: strokeWidth)
            )
            .cornerRadius(cornerRadius)
        }
        .frame(height: barHeight)
    }
}
