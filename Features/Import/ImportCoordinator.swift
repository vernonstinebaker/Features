#if os(macOS)
import AppKit
#endif
import Foundation

#if canImport(XMLCoder)
import XMLCoder
#endif

/// Responsible for importing FDDI XML files and producing a `FeaturesDocument.DocumentSnapshot`.
/// - Note: UI interactions (panels/alerts) are macOS-only and kept in `importWithUI()`.
enum ImportCoordinator {
    enum ImportError: Error {
        case xmlCoderUnavailable
        case decodingFailed(Error)
        case writingFailed(Error)
    }

    /// Decode FDDI data into a `Program` using the existing `FDDIXMLMapper` and wrap into a `DocumentSnapshot`.
    /// - Parameter data: raw FDDI XML data
    /// - Returns: `FeaturesDocument.DocumentSnapshot` ready to be written as a `.features` file
    static func snapshot(fromFDDIData data: Data) throws -> FeaturesDocument.DocumentSnapshot {
#if canImport(XMLCoder)
        do {
            let program = try FDDIXMLMapper.decode(data: data)
            let snapshot = FeaturesDocument.DocumentSnapshot(rootNode: .program(program), unassignedFeatures: [])
            return snapshot
        } catch {
            throw ImportError.decodingFailed(error)
        }
#else
        throw ImportError.xmlCoderUnavailable
#endif
    }

#if os(macOS)
    /// Present an open panel to the user, import the selected file, write a temporary .features file, and open it.
    /// This method returns immediately; UI callbacks are used to present errors.
    static func importWithUI() {
#if canImport(XMLCoder)
        let panel = NSOpenPanel()
        panel.allowedFileTypes = ["fddi", "xml"]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            do {
                let data = try Data(contentsOf: url)
                let snapshot = try snapshot(fromFDDIData: data)
                let jsonData = try JSONEncoder().encode(snapshot)
                let tmpURL = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("Imported-\(UUID().uuidString).features")
                try jsonData.write(to: tmpURL)
                DispatchQueue.main.async {
                    NSDocumentController.shared.openDocument(withContentsOf: tmpURL, display: true) { doc, wasOpened, error in
                        if let error = error {
                            let alert = NSAlert(error: error)
                            alert.runModal()
                        }
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    let alert = NSAlert(error: error)
                    alert.runModal()
                }
            }
        }
#else
        let alert = NSAlert()
        alert.messageText = "Import not available"
        alert.informativeText = "FDDI XML import requires the XMLCoder package. Please enable it in the project."
        alert.runModal()
#endif
    }
#endif
}
