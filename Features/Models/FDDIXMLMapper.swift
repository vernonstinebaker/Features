import Foundation

#if canImport(XMLCoder)
import XMLCoder

/// Mapper between existing domain model objects and the XML DTO layer.
/// This layer is intentionally pure (no side-effects / undo) so it can be unit tested easily.
enum FDDIXMLMapper {
    // MARK: - Public API
    static func programToDTO(_ program: Program) -> FDDIProgramDTO {
        var dto = FDDIProgramDTO(id: program.id.uuidString,
                                 name: program.name,
                                 program: nil,
                                 project: program.projects.map { projectToDTO($0) },
                                 progress: nil) // domain Program currently has no explicit Progress node
        return dto
    }

    static func dtoToProgram(_ dto: FDDIProgramDTO) -> Program {
        let program = Program(id: UUID(uuidString: dto.id ?? UUID().uuidString) ?? UUID(), name: dto.name ?? "")
        // Only project children currently supported (no nested programs in domain model)
        if let projects = dto.project { program.projects = projects.map { dtoToProject($0) } }
        return program
    }

    // MARK: - Encode / Decode helpers
    /// Encode a Program domain object to XML Data.
    static func encode(program: Program, pretty: Bool = true) throws -> Data {
        let rootDTO = FDDIRootDTO.program(programToDTO(program))
        let encoder = XMLEncoder()
        encoder.outputFormatting = pretty ? [.prettyPrinted] : []
        encoder.shouldProcessNamespaces = false
        return try encoder.encode(rootDTO, withRootKey: rootElementName(for: rootDTO), rootAttributes: [:])
    }

    /// Decode XML Data to a Program or Project domain root (returns Program for consistency; wraps single Project in a Program if needed).
    static func decode(data: Data) throws -> Program {
        let decoder = XMLDecoder()
        decoder.shouldProcessNamespaces = false
        let root = try decoder.decode(FDDIRootDTO.self, from: data)
        switch root {
        case .program(let p):
            return dtoToProgram(p)
        case .project(let proj):
            // Wrap solitary project in a synthetic program (no name) to keep domain expectations.
            let program = Program(name: "")
            program.projects = [dtoToProject(proj)]
            return program
        }
    }

    // MARK: - Internal mapping (Downwards)
    private static func projectToDTO(_ project: Project) -> FDDIProjectDTO {
        FDDIProjectDTO(id: project.id.uuidString,
                       name: project.name,
                       aspect: project.aspects.map { aspectToDTO($0) },
                       progress: nil)
    }

    private static func aspectToDTO(_ aspect: Aspect) -> FDDIAspectDTO {
        let infoDTO: FDDIAspectInfoDTO? = aspect.info.flatMap { aspectInfoToDTO($0) }
        return FDDIAspectDTO(id: aspect.id.uuidString,
                             name: aspect.name,
                             info: infoDTO,
                             subject: aspect.subjects.map { subjectToDTO($0) },
                             progress: nil)
    }

    private static func aspectInfoToDTO(_ info: AspectInfo) -> FDDIAspectInfoDTO {
        let defs = (info.milestoneDefinitions ?? []).map { def in
            FDDIMilestoneInfoDTO(id: def.id.uuidString,
                                 name: def.name,
                                 effort: def.effort)
        }
        return FDDIAspectInfoDTO(id: nil,
                                 subjectName: info.subjectName,
                                 activityName: info.activityName,
                                 featureName: info.featureName,
                                 milestoneName: info.milestoneName,
                                 milestoneInfo: defs)
    }

    private static func subjectToDTO(_ subject: Subject) -> FDDISubjectDTO {
        FDDISubjectDTO(id: subject.id.uuidString,
                       prefix: subject.prefix ?? "",
                       name: subject.name,
                       activity: (subject.activities ?? []).map { activityToDTO($0) },
                       progress: nil)
    }

    private static func activityToDTO(_ activity: Activity) -> FDDIActivityDTO {
        FDDIActivityDTO(id: activity.id.uuidString,
                        name: activity.name,
                        initials: activity.initials,
                        feature: (activity.features ?? []).enumerated().map { index, feature in featureToDTO(feature, index: index) },
                        progress: nil,
                        target: activity.target)
    }

    private static func featureToDTO(_ feature: Feature, index: Int) -> FDDIFeatureDTO {
        let seq = feature.displayOrder ?? index + 1
        let milestones = (feature.milestones ?? []).map { milestoneToDTO($0) }
        return FDDIFeatureDTO(id: feature.id.uuidString,
                              name: feature.name,
                              initials: feature.initials,
                              milestone: milestones,
                              remarks: nil, // remarks not modeled yet in domain
                              progress: feature.progress.flatMap { progressToDTO($0) },
                              seq: seq)
    }

    private static func milestoneToDTO(_ milestone: Milestone) -> FDDIMilestoneDTO {
        FDDIMilestoneDTO(id: milestone.id.uuidString,
                         planned: milestone.planned.flatMap { dateToXMLDate($0) } ?? dateToXMLDate(Date()),
                         actual: milestone.actual.flatMap { dateToXMLDate($0) },
                         status: milestone.status.flatMap { statusToXML($0) })
    }

    private static func progressToDTO(_ progress: Progress) -> FDDIProgressDTO {
        // Interpret completion as raw completed count.
        FDDIProgressDTO(id: nil,
                        kpi: nil,
                        count: nil,
                        completion: progress.completed,
                        status: nil)
    }

    // MARK: - Internal mapping (Upwards)
    private static func dtoToProject(_ dto: FDDIProjectDTO) -> Project {
        let project = Project(id: UUID(uuidString: dto.id ?? UUID().uuidString) ?? UUID(), name: dto.name)
        project.aspects = (dto.aspect ?? []).map { dtoToAspect($0) }
        return project
    }

    private static func dtoToAspect(_ dto: FDDIAspectDTO) -> Aspect {
        let aspect = Aspect(id: UUID(uuidString: dto.id ?? UUID().uuidString) ?? UUID(), name: dto.name)
        if let infoDTO = dto.info { aspect.info = dtoToAspectInfo(infoDTO) }
        aspect.subjects = (dto.subject ?? []).map { dtoToSubject($0) }
        return aspect
    }

    private static func dtoToAspectInfo(_ dto: FDDIAspectInfoDTO) -> AspectInfo {
        let info = AspectInfo()
        info.subjectName = dto.subjectName
        info.activityName = dto.activityName
        info.featureName = dto.featureName
        info.milestoneName = dto.milestoneName
        let defs = dto.milestoneInfo.map { defDTO in
            MilestoneDefinition(name: defDTO.name, effort: defDTO.effort, id: UUID(uuidString: defDTO.id ?? UUID().uuidString) ?? UUID())
        }
        info.milestoneDefinitions = defs
        return info
    }

    private static func dtoToSubject(_ dto: FDDISubjectDTO) -> Subject {
        let subject = Subject(id: UUID(uuidString: dto.id ?? UUID().uuidString) ?? UUID(), name: dto.name)
        if !dto.prefix.isEmpty { subject.prefix = dto.prefix }
        subject.activities = (dto.activity ?? []).map { dtoToActivity($0) }
        return subject
    }

    private static func dtoToActivity(_ dto: FDDIActivityDTO) -> Activity {
        let activity = Activity(id: UUID(uuidString: dto.id ?? UUID().uuidString) ?? UUID(), name: dto.name)
        activity.initials = dto.initials
        activity.target = dto.target
        activity.features = (dto.feature ?? []).map { dtoToFeature($0) }
        // Renumber features to maintain sequence display order.
        activity.renumberFeatures()
        return activity
    }

    private static func dtoToFeature(_ dto: FDDIFeatureDTO) -> Feature {
        let feature = Feature(id: UUID(uuidString: dto.id ?? UUID().uuidString) ?? UUID(), name: dto.name)
        feature.initials = dto.initials
        feature.displayOrder = dto.seq
        if let milestones = dto.milestone { feature.milestones = milestones.map { dtoToMilestone($0) } }
        feature.progress = dto.progress.flatMap { dtoToProgress($0) }
        return feature
    }

    private static func dtoToMilestone(_ dto: FDDIMilestoneDTO) -> Milestone {
        let def = MilestoneDefinition(name: "", effort: 0) // definition unknown in instance context (schema has no reference), placeholder
        let milestone = Milestone(id: UUID(uuidString: dto.id ?? UUID().uuidString) ?? UUID(),
                                  planned: dto.planned.xmlDateToDate(),
                                  definition: def,
                                  status: xmlToStatus(dto.status),
                                  actual: dto.actual.flatMap { $0.xmlDateToDate() })
        return milestone
    }

    private static func dtoToProgress(_ dto: FDDIProgressDTO) -> Progress {
        Progress(completed: dto.completion)
    }

    // MARK: - Helpers
    private static func rootElementName(for root: FDDIRootDTO) -> String {
        switch root { case .program: return "program"; case .project: return "project" }
    }

    private static func dateToXMLDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    private static func statusToXML(_ status: FeatureStatus) -> FDDIStatus {
        switch status {
        case .notStarted: return .notstarted
        case .inProgress: return .underway
        case .attention: return .attention
        case .complete: return .complete
        case .blocked: return .attention
        case .deferred: return .inactive
        case .inactive: return .inactive
        }
    }

    private static func xmlToStatus(_ status: FDDIStatus?) -> FeatureStatus {
        guard let status = status else { return .notStarted }
        switch status {
        case .notstarted: return .notStarted
        case .underway: return .inProgress
        case .attention: return .attention
        case .complete: return .complete
        case .inactive: return .inactive
        }
    }
}

// MARK: - Date parsing helper
private extension String {
    func xmlDateToDate() -> Date? {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: self)
    }
}

#endif
