import SwiftUI
import Combine

struct LimitedNumericTextField: View {
    @Binding var value: Int
    let range: ClosedRange<Int>
    @State private var text: String = ""
    @State private var isValid: Bool = true

    var body: some View {
        TextField("", text: $text)
            .onSubmit {
                if let intValue = Int(text), range.contains(intValue) {
                    value = intValue
                    isValid = true
                } else {
                    text = "\(value)"
                    isValid = false
                }
            }
            .onAppear {
                text = "\(value)"
            }
            .onChange(of: text) { 
                let filtered = text.filter { "0123456789".contains($0) }
                if filtered != text {
                    text = filtered
                }
                
                if let intValue = Int(filtered), range.contains(intValue) {
                    value = intValue
                    isValid = true
                } else {
                    isValid = false
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 5)
                    .stroke(isValid ? Color.clear : Color.red, lineWidth: 2)
            )
    }
}
