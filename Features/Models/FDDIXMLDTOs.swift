#if canImport(XMLCoder)
import Foundation
import XMLCoder

// DTO types matching the parts of the FDDI XML we care about.
// Keep them internal to avoid exposing XMLCoder types across the module surface.

struct FDDIProgramDTO: Codable {
    var project: [FDDIProjectDTO]? = nil
}

struct FDDIProjectDTO: Codable {
    var name: String?
    var aspect: [FDDIAspectDTO]? = nil
    // ns3:workpackage elements may appear as extension; represent as optional
    var workpackage: [FDDIWorkPackageDTO]? = nil

    enum CodingKeys: String, CodingKey {
        case name
        case aspect
        case workpackage = "workpackage"
    }
}

struct FDDIAspectDTO: Codable {
    var name: String?
    var info: FDDIAspectInfoDTO? = nil
    var subject: [FDDISubjectDTO]? = nil
}

struct FDDIAspectInfoDTO: Codable {
    var subjectName: String?    // may map from <info><subjectName>
    var activityName: String?
    var featureName: String?
    var milestoneName: String?
    var milestoneDefinition: [FDDIMilestoneDefinitionDTO]? = nil

    enum CodingKeys: String, CodingKey {
        case subjectName = "subjectName"
        case activityName = "activityName"
        case featureName = "featureName"
        case milestoneName = "milestoneName"
        case milestoneDefinition = "milestoneDefinition"
    }
}

struct FDDIMilestoneDefinitionDTO: Codable {
    var name: String?
    var effort: Int?
}

struct FDDISubjectDTO: Codable {
    var name: String?
    var prefix: String?
    var activity: [FDDIActivityDTO]? = nil
}

struct FDDIActivityDTO: Codable {
    var name: String?
    var target: String?    // gYearMonth or other string forms
    var feature: [FDDIFeatureDTO]? = nil
}

struct FDDIFeatureDTO: Codable {
    // attributes
    var seq: Int?            // feature sequence
    var name: String?
    var initials: String?
    var milestone: [FDDIFeatureMilestoneDTO]? = nil
    var progress: FDDIProgressDTO? = nil

    enum CodingKeys: String, CodingKey {
        case seq
        case name
        case initials
        case milestone
        case progress
    }
}

struct FDDIFeatureMilestoneDTO: Codable {
    var planned: String?    // date string
    var status: String?
    var name: String?       // name of the milestone (schema sometimes keeps name)
}

struct FDDIProgressDTO: Codable {
    var percent: Int?
}

struct FDDIWorkPackageDTO: Codable {
    var id: String?
    var name: String?
}

#endif
