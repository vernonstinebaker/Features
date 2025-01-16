//
//  ContentView.swift
//  Features
//
//  Created by Vernon Stinebaker on 1/16/25.
//

import SwiftUI

struct ContentView: View {
    @Binding var document: FeaturesDocument

    var body: some View {
        TextEditor(text: $document.text)
    }
}

#Preview {
    ContentView(document: .constant(FeaturesDocument()))
}
