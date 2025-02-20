import SwiftUI

struct FeatureProgressView: View {
    let progress: Progress?
    @EnvironmentObject var document: FeaturesDocument
    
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
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.white)
                    .frame(height: ViewConstants.progressBarHeight)

                Rectangle()
                    .fill(Color.yellow.opacity(0.5))
                    .frame(
                        width: geometry.size.width * (progress != nil && progress!.milestones != nil && !progress!.milestones!.isEmpty ? CGFloat(Double(progress!.completed) / Double(progress!.milestones!.reduce(0, { $0 + ($1.definition?.effort ?? 0) }))) : 0),
                        height: ViewConstants.progressBarHeight
                    )

                Text(percentageText)
                    .frame(
                        width: geometry.size.width,
                        height: ViewConstants.progressBarHeight,
                        alignment: .center
                    )
                    .font(.caption)
                    .bold()
                    .foregroundColor(.black)
            }
            .frame(height: ViewConstants.progressBarHeight)
            .overlay(
                RoundedRectangle(cornerRadius: ViewConstants.cornerRadius)
                    .stroke(Color.black, lineWidth: 0.5)
            )
            .cornerRadius(ViewConstants.cornerRadius)
        }
        .frame(height: ViewConstants.progressBarHeight)
    }
}
