import SwiftUI

struct DatePickerView: View {
    @Binding var date: Date
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack {
            if isPresented {
                VStack {
                    DatePicker(
                        "",
                        selection: $date,
                        displayedComponents: .date
                    )
                    .datePickerStyle(GraphicalDatePickerStyle())
                    .labelsHidden()
                    .background(Color(.secondarySystemFill))
                    .cornerRadius(8)
                    .shadow(radius: 10)
                    .padding()
                    #if os(iOS)
                    .scaleEffect(x: 0.6, y: 0.45)
                    #endif
                    .frame(width: 156 * 1.6, height: 156 * 0.7)
                    .onChange(of: date) {
                        isPresented = false
                    }
                }
                .frame(width: 156, height: 156 * 0.7)
                .background(Color.clear)
            }
        }
        .frame(width: 156, height: isPresented ? 156 * 1.3 : 0)
        .clipped()
        .animation(.easeInOut, value: isPresented)
        .transition(.move(edge: .bottom))
        .padding(5)
    }
}
