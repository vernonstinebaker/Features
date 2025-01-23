import SwiftUI

struct FeatureProgressView: View {
    let progress: Progress?

    private var percentageText: String {
        if let progress = progress {
            return "\(Int((Double(progress.completed) / Double(progress.total)) * 100))%"
        } else {
            return "0%"
        }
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
                        width: geometry.size.width * (progress != nil ? CGFloat(Double(progress!.completed) / Double(progress!.total)) : 0),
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
