#if canImport(XMLCoder)
import XCTest
@testable import Features

final class FDDIXMLMapperTests: XCTestCase {
    func testEncodeDecodeRoundTripSimpleProgram() throws {
        // Build domain model
        let program = Program(name: "Demo Program")
        let project = Project(name: "Proj A")
        let aspect = Aspect(name: "Aspect 1")
        let info = AspectInfo()
        info.subjectName = "Subject Area"
        info.activityName = "Business Activity"
        info.featureName = "Feature"
        info.milestoneName = "Milestone"
        info.milestoneDefinitions = [
            MilestoneDefinition(name: "Design", effort: 5),
            MilestoneDefinition(name: "Build", effort: 10)
        ]
        aspect.info = info

        let subject = Subject(name: "Core")
        subject.prefix = "CORE"

        let activity = Activity(name: "API")
        activity.target = "2025-12" // gYearMonth style

        // Feature with milestones (definitions will not round-trip perfectly due to schema limitation)
        let fMilestones = info.milestoneDefinitions?.map { def in
            Milestone(planned: Date(), definition: def)
        }
        let feature = Feature(name: "Auth", milestones: fMilestones)
        feature.displayOrder = 1
        feature.initials = "AB"

        activity.features = [feature]
        subject.activities = [activity]
        aspect.subjects = [subject]
        project.aspects = [aspect]
        program.projects = [project]

        // Encode
        let data = try FDDIXMLMapper.encode(program: program, pretty: true)
        XCTAssertFalse(data.isEmpty)

        // Decode
        let decodedProgram = try FDDIXMLMapper.decode(data: data)
        XCTAssertEqual(decodedProgram.projects.count, 1)
        XCTAssertEqual(decodedProgram.projects.first?.aspects.count, 1)
        let decodedAspect = decodedProgram.projects.first!.aspects.first!
        XCTAssertEqual(decodedAspect.subjects.count, 1)
        let decodedSubject = decodedAspect.subjects.first!
        XCTAssertEqual(decodedSubject.activities?.count, 1)
        let decodedActivity = decodedSubject.activities!.first!
        XCTAssertEqual(decodedActivity.features?.count, 1)
        let decodedFeature = decodedActivity.features!.first!
        XCTAssertEqual(decodedFeature.displayOrder, 1)
        XCTAssertEqual(decodedFeature.initials, "AB")
        // Milestones exist but their definitions are placeholders (schema lacks linkage)
        if let ms = decodedFeature.milestones {
            XCTAssertEqual(ms.count, fMilestones?.count)
        } else {
            XCTFail("Expected milestones round-trip")
        }
    }
}
#endif
