//
//  MilestoneDefinitionRow.swift
//  f4
//
//  Created by Vernon Stinebaker on 1/16/25.
//


import SwiftUI

struct MilestoneDefinitionRow: View {
    @Binding var definition: MilestoneDefinition
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            TextField("Name", text: $definition.name)
                .textFieldStyle(.plain)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            TextField("", value: $definition.effort, format: .number)
                .textFieldStyle(.plain)
                .frame(width: 80)
                .multilineTextAlignment(.trailing)
            
            Button(action: onDelete) {
                Image(systemName: "minus.circle.fill")
                    .foregroundColor(.red)
            }
            .buttonStyle(.plain)
            .frame(width: 30)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(.textBackgroundColor))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.separatorColor))
                .opacity(0.3),
            alignment: .bottom
        )
    }
}

struct EmptyMilestoneDefinitionRow: View {
    var body: some View {
        HStack {
            Text("")
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("")
                .frame(width: 80)
            Text("")
                .frame(width: 30)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(.textBackgroundColor))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(.separatorColor))
                .opacity(0.3),
            alignment: .bottom
        )
    }
}