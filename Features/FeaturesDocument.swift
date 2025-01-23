import Foundation
import SwiftUI
import UniformTypeIdentifiers

class FeaturesDocument: ReferenceFileDocument {
    @Published var appState: AppState
    
    static var readableContentTypes: [UTType] { [.featuresDocument] }
    static var writableContentTypes: [UTType] { [.featuresDocument] }
    
    init() {
        self.appState = AppState()
        self.appState.setDocument(self)
    }
    
    typealias Snapshot = FDDNode
    
    func snapshot(contentType: UTType) throws -> Snapshot {
        guard let rootNode = appState.rootNode else { throw CocoaError(.fileWriteUnknown) }
        return rootNode
    }
    
    required init(configuration: ReadConfiguration) throws {
        self.appState = AppState()
        guard let data = configuration.file.regularFileContents else { return }
        let rootNode = try FDDNode.decodePolymorphic(from: data)
        appState.rootNode = rootNode
        appState.selectedNode = rootNode
        appState.setDocument(self)
    }
    
    func fileWrapper(snapshot: Snapshot, configuration: WriteConfiguration) throws -> FileWrapper {
        let encoder = JSONEncoder()
        let data = try encoder.encode(snapshot)
        return FileWrapper(regularFileWithContents: data)
    }
    
    func createRootNode(rootNodeType: NodeType) {
        guard rootNodeType.canBeRoot else { return }
        
        let rootNode: FDDNode
        switch rootNodeType {
        case .program: rootNode = Program(name: "New Program")
        case .project: rootNode = Project(name: "New Project")
        default: return
        }
        
        appState.rootNode = rootNode
        appState.selectedNode = rootNode
    }
}

extension UTType {
    static var featuresDocument: UTType { UTType(exportedAs: "plus.agility.features") }
}
