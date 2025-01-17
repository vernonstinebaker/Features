import Foundation
import SwiftUI
import UniformTypeIdentifiers

class FeaturesDocument: ReferenceFileDocument {
    @Published var rootNode: FDDNode

    static var readableContentTypes: [UTType] { [.featuresDocument] }
    static var writableContentTypes: [UTType] { [.featuresDocument] }

    init(rootNode: FDDNode = Program(name: "Root Program")) {
        self.rootNode = rootNode
    }

    typealias Snapshot = FDDNode

    func snapshot(contentType: UTType) throws -> Snapshot {
        return rootNode
    }

    required init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
                
        do {
            let rootNode = try JSONDecoder().decode(RootNode.self, from: data)
            switch rootNode {
            case .program(let program):
                self.rootNode = program
            case .project(let project):
                self.rootNode = project
            }
            print("Successfully decoded rootNode: \(rootNode)")
        } catch {
            print("Failed to decode JSON: \(error)")
            throw error
        }
    }
    
    func fileWrapper(snapshot: Snapshot, configuration: WriteConfiguration) throws -> FileWrapper {
        let encoder = JSONEncoder()
        let data = try encoder.encode(snapshot)
        return FileWrapper(regularFileWithContents: data)
    }
}

extension UTType {
    static var featuresDocument: UTType {
        UTType(exportedAs: "plus.agility.features", conformingTo: .data)
    }
}
