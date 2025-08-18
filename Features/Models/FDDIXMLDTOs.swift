import Foundation

#if canImport(XMLCoder)
import XMLCoder

public enum FDDIStatus: String, Codable { case notstarted, underway, attention, complete, inactive }
public protocol FDDIIdentified { var id: String? { get set } }

// MARK: - Program
public struct FDDIProgramDTO: Codable, FDDIIdentified, DynamicNodeEncoding {
    public var id: String?
    public var name: String?
    public var program: [FDDIProgramDTO]?    // child programs
    public var project: [FDDIProjectDTO]?    // child projects
    public var progress: FDDIProgressDTO?
    enum CodingKeys: String, CodingKey { case id = "@id", name, program, project, progress }
    public static func nodeEncoding(for key: CodingKey) -> XMLCoder.NodeEncoding { key.stringValue.hasPrefix("@") ? .attribute : .element }
    public func validateChoice() -> Bool { let hasPrograms = (program?.isEmpty == false); let hasProjects = (project?.isEmpty == false); return !(hasPrograms && hasProjects) }
}

// MARK: - Project
public struct FDDIProjectDTO: Codable, FDDIIdentified, DynamicNodeEncoding {
    public var id: String?
    public var name: String
    public var aspect: [FDDIAspectDTO]?
    public var progress: FDDIProgressDTO?
    enum CodingKeys: String, CodingKey { case id = "@id", name, aspect, progress }
    public static func nodeEncoding(for key: CodingKey) -> XMLCoder.NodeEncoding { key.stringValue.hasPrefix("@") ? .attribute : .element }
}

// MARK: - Aspect
public struct FDDIAspectDTO: Codable, FDDIIdentified, DynamicNodeEncoding {
    public var id: String?
    public var name: String
    public var info: FDDIAspectInfoDTO?
    public var subject: [FDDISubjectDTO]?
    public var progress: FDDIProgressDTO?
    enum CodingKeys: String, CodingKey { case id = "@id", name, info, subject, progress }
    public static func nodeEncoding(for key: CodingKey) -> XMLCoder.NodeEncoding { key.stringValue.hasPrefix("@") ? .attribute : .element }
}

// MARK: - AspectInfo
public struct FDDIAspectInfoDTO: Codable, FDDIIdentified, DynamicNodeEncoding {
    public var id: String?
    public var subjectName: String
    public var activityName: String
    public var featureName: String
    public var milestoneName: String
    public var milestoneInfo: [FDDIMilestoneInfoDTO]
    enum CodingKeys: String, CodingKey { case id = "@id", subjectName, activityName, featureName, milestoneName, milestoneInfo }
    public static func nodeEncoding(for key: CodingKey) -> XMLCoder.NodeEncoding { key.stringValue.hasPrefix("@") ? .attribute : .element }
}

// MARK: - Milestone definition (milestoneInfo)
public struct FDDIMilestoneInfoDTO: Codable, FDDIIdentified, DynamicNodeEncoding {
    public var id: String?
    public var name: String
    public var effort: Int
    enum CodingKeys: String, CodingKey { case id = "@id", name, effort = "@effort" }
    public static func nodeEncoding(for key: CodingKey) -> XMLCoder.NodeEncoding { key.stringValue.hasPrefix("@") ? .attribute : .element }
}

// MARK: - Subject
public struct FDDISubjectDTO: Codable, FDDIIdentified, DynamicNodeEncoding {
    public var id: String?
    public var prefix: String
    public var name: String
    public var activity: [FDDIActivityDTO]?
    public var progress: FDDIProgressDTO?
    enum CodingKeys: String, CodingKey { case id = "@id", prefix, name, activity, progress }
    public static func nodeEncoding(for key: CodingKey) -> XMLCoder.NodeEncoding { key.stringValue.hasPrefix("@") ? .attribute : .element }
}

// MARK: - Activity
public struct FDDIActivityDTO: Codable, FDDIIdentified, DynamicNodeEncoding {
    public var id: String?
    public var name: String
    public var initials: String?
    public var feature: [FDDIFeatureDTO]?
    public var progress: FDDIProgressDTO?
    public var target: String? // gYearMonth
    enum CodingKeys: String, CodingKey { case id = "@id", name, initials, feature, progress, target = "@target" }
    public static func nodeEncoding(for key: CodingKey) -> XMLCoder.NodeEncoding { key.stringValue.hasPrefix("@") ? .attribute : .element }
}

// MARK: - Feature
public struct FDDIFeatureDTO: Codable, FDDIIdentified, DynamicNodeEncoding {
    public var id: String?
    public var name: String
    public var initials: String?
    public var milestone: [FDDIMilestoneDTO]?
    public var remarks: [FDDINoteDTO]?
    public var progress: FDDIProgressDTO?
    public var seq: Int
    enum CodingKeys: String, CodingKey { case id = "@id", name, initials, milestone, remarks, progress, seq = "@seq" }
    public static func nodeEncoding(for key: CodingKey) -> XMLCoder.NodeEncoding { key.stringValue.hasPrefix("@") ? .attribute : .element }
}

// MARK: - Note (remarks)
public struct FDDINoteDTO: Codable, FDDIIdentified, DynamicNodeEncoding {
    public var id: String?
    public var text: String?
    public var initials: String?
    public var entered: String?
    enum CodingKeys: String, CodingKey { case id = "@id", initials, entered = "@entered" }
    public static func nodeEncoding(for key: CodingKey) -> XMLCoder.NodeEncoding { key.stringValue.hasPrefix("@") ? .attribute : .element }
}

// MARK: - Milestone instance
public struct FDDIMilestoneDTO: Codable, FDDIIdentified, DynamicNodeEncoding {
    public var id: String?
    public var planned: String
    public var actual: String?
    public var status: FDDIStatus?
    enum CodingKeys: String, CodingKey { case id = "@id", planned = "@planned", actual = "@actual", status = "@status" }
    public static func nodeEncoding(for key: CodingKey) -> XMLCoder.NodeEncoding { .attribute }
}

// MARK: - Progress
public struct FDDIProgressDTO: Codable, FDDIIdentified, DynamicNodeEncoding {
    public struct KPI: Codable, DynamicNodeEncoding {
        public var status: FDDIStatus
        public var count: Int
        enum CodingKeys: String, CodingKey { case status = "@status", count = "@count" }
        public static func nodeEncoding(for key: CodingKey) -> XMLCoder.NodeEncoding { .attribute }
    }
    public var id: String?
    public var kpi: [KPI]?
    public var count: Int? // default 1 if nil
    public var completion: Int
    public var status: FDDIStatus?
    enum CodingKeys: String, CodingKey { case id = "@id", kpi, count = "@count", completion = "@completion", status = "@status" }
    public static func nodeEncoding(for key: CodingKey) -> XMLCoder.NodeEncoding { key.stringValue.hasPrefix("@") ? .attribute : .element }
}

// MARK: - Root Wrapper
public enum FDDIRootDTO: Codable {
    case program(FDDIProgramDTO)
    case project(FDDIProjectDTO)
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let p = try? container.decode(FDDIProgramDTO.self) { self = .program(p); return }
        if let pr = try? container.decode(FDDIProjectDTO.self) { self = .project(pr); return }
        throw DecodingError.dataCorruptedError(in: container, debugDescription: "Expected program or project root")
    }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self { case .program(let p): try c.encode(p); case .project(let pr): try c.encode(pr) }
    }
}

#endif
