import Foundation

struct Note: Codable, Equatable, Hashable {
    var initials: String?
    var extensionElements: [String: String]?
    var baseAttributes: BaseAttributes?
    var entered: Date?
    var text: String?

    init(
        initials: String? = nil,
        extensionElements: [String: String]? = nil,
        baseAttributes: BaseAttributes? = nil,
        entered: Date? = nil,
        text: String? = nil
    ) {
        self.initials = initials
        self.extensionElements = extensionElements
        self.baseAttributes = baseAttributes
        self.entered = entered
        self.text = text
    }
}
