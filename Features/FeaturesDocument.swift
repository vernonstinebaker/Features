import Foundation
import SwiftUI
import UniformTypeIdentifiers

class FeaturesDocument: ReferenceFileDocument {
    @Published var rootNode: FDDNode?
    @Published var selectedNode: FDDNode?

    static var readableContentTypes: [UTType] { [.featuresDocument] }
    static var writableContentTypes: [UTType] { [.featuresDocument] }

    init() {
        self.rootNode = nil
        self.selectedNode = nil
    }
    
    func createRootNode(rootNodeType: NodeType) {
        let rootNode: FDDNode
        switch rootNodeType {
        case .program:
            rootNode = Program(name: "New Program")
        case .project:
            rootNode = Project(name: "New Project")
        default:
            fatalError("Invalid root node type")
        }
        self.rootNode = rootNode
        self.selectedNode = rootNode // set selected node when created.
    }

    typealias Snapshot = FDDNode

    func snapshot(contentType: UTType) throws -> Snapshot {
        guard let rootNode = rootNode else {
            throw CocoaError(.fileWriteUnknown)
        }
        return rootNode
    }

    required init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            self.rootNode = nil
            self.selectedNode = nil
            return
        }
                
        do {
            let rootNode = try FDDNode.decodePolymorphic(from: data)
            self.rootNode = rootNode
            self.selectedNode = rootNode // set selected node when loaded
        } catch {
            self.rootNode = nil
            self.selectedNode = nil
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
