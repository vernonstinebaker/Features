import SwiftUI

struct FeatureDueDateView: View {
    @Binding var dueDate: Date
    @Binding var isPresented: Bool
    
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/yy"
        return formatter
    }()
    
    var body: some View {
        Text(Self.dateFormatter.string(from: dueDate))
            .font(.caption)
            .bold()
            .foregroundColor(.black)
            .onTapGesture {
                withAnimation {
                    isPresented.toggle()
                }
            }
            .background(
                DatePickerView(date: $dueDate, isPresented: $isPresented),
                alignment: .bottom
            )
            .padding(5)
    }
}
