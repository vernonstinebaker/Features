//
//  FeaturesApp.swift
//  Features
//
//  Created by Vernon Stinebaker on 1/16/25.
//

import SwiftUI

@main
struct FeaturesApp: App {
    var body: some Scene {
        DocumentGroup(newDocument: FeaturesDocument()) { file in
            ContentView(document: file.$document)
        }
    }
}
