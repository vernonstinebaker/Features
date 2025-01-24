import Foundation
import SwiftUI
import UniformTypeIdentifiers

class FeaturesDocument: ReferenceFileDocument {
    @Published var appState: AppState
    @Published var unassignedFeatures: [Feature] = []
    
    static var readableContentTypes: [UTType] { [.featuresDocument] }
    static var writableContentTypes: [UTType] { [.featuresDocument] }
    
    init() {
        self.appState = AppState()
        self.appState.setDocument(self)
    }
    
    struct DocumentSnapshot: Codable {
        var rootNode: RootNode?
        var unassignedFeatures: [Feature]
    }
    
    typealias Snapshot = DocumentSnapshot
    
    func snapshot(contentType: UTType) throws -> Snapshot {
        return DocumentSnapshot(rootNode: appState.rootNode.map { node in
            switch node.type {
            case .program:
                return .program(node as! Program)
            case .project:
                return .project(node as! Project)
            default:
                fatalError("Unsupported root node type")
            }
        }, unassignedFeatures: unassignedFeatures)
    }
    
    required init(configuration: ReadConfiguration) throws {
        self.appState = AppState()
        guard let data = configuration.file.regularFileContents else { return }
        let decoder = JSONDecoder()
        
        do {
            let snapshot = try decoder.decode(DocumentSnapshot.self, from: data)
            switch snapshot.rootNode {
            case .program(let program):
                appState.rootNode = program
            case .project(let project):
                appState.rootNode = project
            case .none:
                appState.rootNode = nil
            }
            unassignedFeatures = snapshot.unassignedFeatures
            
        } catch {
            print("Failed to decode DocumentSnapshot, attempting to decode as RootNode: \(error)")
            do {
                appState.rootNode = try FDDNode.decodePolymorphic(from: data)
            } catch {
                print("Failed to decode as RootNode: \(error)")
                throw error
            }
        }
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
    
    func createFeature() -> Feature {
        let newFeature = Feature(name: "New Feature")
        unassignedFeatures.append(newFeature)
        return newFeature
    }
    
    func deleteFeature(feature: Feature) {
        if let index = unassignedFeatures.firstIndex(where: { $0.id == feature.id }) {
            unassignedFeatures.remove(at: index)
        }
    }
}

extension UTType {
    static var featuresDocument: UTType { UTType(exportedAs: "plus.agility.features") }
}
