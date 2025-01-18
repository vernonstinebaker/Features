import XCTest
@testable import Features

final class ProgramTests: XCTestCase {

    var program: Program!
    var project: Project!

    override func setUp() {
        super.setUp()
        program = Program(name: "Test Program")
        project = Project(name: "Test Project")
    }

    override func tearDown() {
        program = nil
        project = nil
        super.tearDown()
    }

    // MARK: - Project Management Tests

    func testAddProject() {
        program.addChild(project)
        XCTAssertEqual(program.projects.count, 1)
        XCTAssertEqual(program.projects.first?.name, "Test Project")
    }

    func testRemoveProject() {
        program.addChild(project)
        program.removeChild(project)
        XCTAssertTrue(program.projects.isEmpty)
    }

    // MARK: - Progress Calculation Tests

    func testCalculateProgress() {
        let feature = Feature(name: "Test Feature")
        let milestone = Milestone(definition: MilestoneDefinition(name: "Milestone", effort: 10))
        feature.milestones = [milestone]
        project.addChild(feature)
        program.addChild(project)

        let progress = program.calculateProgress()
        XCTAssertNotNil(progress)
        XCTAssertEqual(progress?.completed, 0)
        XCTAssertEqual(progress?.total, 10)
    }
}
