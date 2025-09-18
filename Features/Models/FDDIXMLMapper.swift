#if canImport(XMLCoder)
import Foundation
import XMLCoder

/// Minimal mapper between FDDI XML DTOs and domain model objects.
/// Exposes two static functions used by tests: `decode(data:)` and `encode(program:pretty:)`.
enum FDDIXMLMapper {
    static let xmlDecoder: XMLDecoder = {
        let d = XMLDecoder()
        d.shouldProcessNamespaces = true
        d.trimValueWhitespaces = true
        return d
    }()

    static let xmlEncoder: XMLEncoder = {
        let e = XMLEncoder()
        e.outputFormatting = [.prettyPrinted]
        return e
    }()

    static func decode(data: Data) throws -> Program {
        // Try to decode top-level program element
        let decoder = xmlDecoder
        decoder.keyDecodingStrategy = .useDefaultKeys
        let dto = try decoder.decode(FDDIProgramDTO.self, from: data)

        // Map DTO -> domain Program
        let program = Program(name: "Imported Program")
        if let projects = dto.project {
            program.projects = projects.map { map(projectDTO: $0) }
        }
        return program
    }

    static func encode(program: Program, pretty: Bool = false) throws -> Data {
        let encoder = xmlEncoder
        encoder.outputFormatting = pretty ? [.prettyPrinted] : []

        // Map domain -> DTO
        var dto = FDDIProgramDTO()
        dto.project = program.projects.map { project in
            map(project: project)
        }
        return try encoder.encode(dto, withRootKey: "program", header: XMLHeader(version: 1.0))
    }

    // MARK: - Mapping helpers

    private static func map(projectDTO dto: FDDIProjectDTO) -> Project {
        let project = Project(name: dto.name ?? "Project")
        if let aspects = dto.aspect {
            project.aspects = aspects.map { map(aspectDTO: $0) }
        }
        if let wps = dto.workpackage {
            project.workPackages = wps.compactMap { wp in
                if let name = wp.name {
                    return WorkPackage(name: name, featureSeqs: [])
                }
                return nil
            }
        }
        return project
    }

    private static func map(aspectDTO dto: FDDIAspectDTO) -> Aspect {
        let a = Aspect(name: dto.name ?? "Aspect")
        if let infoDTO = dto.info {
            let info = AspectInfo()
            info.subjectName = infoDTO.subjectName ?? info.subjectName
            info.activityName = infoDTO.activityName ?? info.activityName
            info.featureName = infoDTO.featureName ?? info.featureName
            info.milestoneName = infoDTO.milestoneName ?? info.milestoneName
            if let defs = infoDTO.milestoneDefinition {
                info.milestoneDefinitions = defs.map { defDTO in
                    MilestoneDefinition(name: defDTO.name ?? "Milestone", effort: defDTO.effort ?? 0)
                }
            }
            a.info = info
        }
        if let subjects = dto.subject {
            a.subjects = subjects.map { map(subjectDTO: $0) }
        }
        return a
    }

    private static func map(subjectDTO dto: FDDISubjectDTO) -> Subject {
        let s = Subject(name: dto.name ?? "Subject")
        s.prefix = dto.prefix
        if let activities = dto.activity {
            s.activities = activities.map { map(activityDTO: $0) }
        }
        return s
    }

    private static func map(activityDTO dto: FDDIActivityDTO) -> Activity {
        let a = Activity(name: dto.name ?? "Activity")
        a.target = dto.target
        if let features = dto.feature {
            a.features = features.map { map(featureDTO: $0) }
        }
        return a
    }

    private static func map(featureDTO dto: FDDIFeatureDTO) -> Feature {
        let f = Feature(name: dto.name ?? "Feature")
        if let seq = dto.seq { f.displayOrder = seq }
        if let initials = dto.initials { f.initials = initials }
        if let mDTOs = dto.milestone {
            // Create placeholder MilestoneDefinitions for each milestone since schema lacks linkage
            let defs = mDTOs.enumerated().map { (idx, m) in
                MilestoneDefinition(name: m.name ?? "Milestone \(idx+1)", effort: 0)
            }
            let ms = zip(mDTOs, defs).map { (mDTO, def) in
                let plannedDate: Date?
                if let p = mDTO.planned {
                    plannedDate = DateUtils.date(from: p) ?? nil
                } else { plannedDate = nil }
                let status: FeatureStatus = {
                    if let s = mDTO.status?.lowercased() {
                        if s.contains("complete") || s.contains("done") { return .complete }
                        if s.contains("start") { return .inProgress }
                    }
                    return .notStarted
                }()
                return Milestone(planned: plannedDate, definition: def, status: status, actual: nil)
            }
            f.milestones = ms
        }
        return f
    }

    // Domain -> DTO
    private static func map(project: Project) -> FDDIProjectDTO {
        var dto = FDDIProjectDTO()
        dto.name = project.name
        dto.aspect = project.aspects.map { aspect in
            map(aspect: aspect)
        }
        if let wps = project.workPackages {
            dto.workpackage = wps.map { wp in
                var w = FDDIWorkPackageDTO()
                w.name = wp.name
                w.id = wp.id.uuidString
                return w
            }
        }
        return dto
    }

    private static func map(aspect: Aspect) -> FDDIAspectDTO {
        var dto = FDDIAspectDTO()
        dto.name = aspect.name
        if let info = aspect.info {
            var infoDTO = FDDIAspectInfoDTO()
            infoDTO.subjectName = info.subjectName
            infoDTO.activityName = info.activityName
            infoDTO.featureName = info.featureName
            infoDTO.milestoneName = info.milestoneName
            if let defs = info.milestoneDefinitions {
                infoDTO.milestoneDefinition = defs.map { def in
                    var d = FDDIMilestoneDefinitionDTO()
                    d.name = def.name
                    d.effort = def.effort
                    return d
                }
            }
            dto.info = infoDTO
        }
        dto.subject = aspect.subjects.map { map(subject: $0) }
        return dto
    }

    private static func map(subject: Subject) -> FDDISubjectDTO {
        var dto = FDDISubjectDTO()
        dto.name = subject.name
        dto.prefix = subject.prefix
        if let activities = subject.activities {
            dto.activity = activities.map { map(activity: $0) }
        }
        return dto
    }

    private static func map(activity: Activity) -> FDDIActivityDTO {
        var dto = FDDIActivityDTO()
        dto.name = activity.name
        dto.target = activity.target
        if let features = activity.features {
            dto.feature = features.map { map(feature: $0) }
        }
        return dto
    }

    private static func map(feature: Feature) -> FDDIFeatureDTO {
        var dto = FDDIFeatureDTO()
        dto.name = feature.name
        dto.seq = feature.displayOrder
        dto.initials = feature.initials
        if let ms = feature.milestones {
            dto.milestone = ms.map { m in
                var md = FDDIFeatureMilestoneDTO()
                md.name = m.definition?.name
                md.status = m.status?.rawValue
                if let planned = m.planned {
                    md.planned = DateUtils.string(from: planned)
                }
                return md
            }
        }
        if let progress = feature.progress {
            var p = FDDIProgressDTO()
            p.percent = progress.completed
            dto.progress = p
        }
        return dto
    }
}
#endif
