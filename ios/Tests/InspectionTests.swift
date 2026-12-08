import XCTest
@testable import SavageSolutions

final class InspectionTests: XCTestCase {
    private func record(_ checks: [InspectionItem: CheckResult], notes: String = "") -> Inspection {
        Inspection(equipment: "TEST-01", operatorName: "Test operator", rentalCompany: "Example rental", site: "Test site", checks: checks, notes: notes)
    }
    private var allChecked: [InspectionItem: CheckResult] {
        Dictionary(uniqueKeysWithValues: InspectionItem.allCases.map { ($0, .satisfactory) })
    }
    func testUncheckedCannotSubmit() {
        XCTAssertFalse(record([:]).complete)
        var checks = allChecked
        checks[.brakes] = .unchecked
        XCTAssertFalse(record(checks).complete)
    }
    func testCompleteInspection() {
        XCTAssertTrue(record(allChecked).complete)
        var blank = record(allChecked)
        blank.equipment = " "
        XCTAssertFalse(blank.complete)
    }
    func testDefectRequiresNotesAndWarns() {
        var checks = allChecked
        checks[.brakes] = .defect
        XCTAssertFalse(record(checks).complete)
        let defective = record(checks, notes: "Example defect")
        XCTAssertTrue(defective.complete)
        XCTAssertTrue(defective.hasDefect)
        XCTAssertTrue(defective.report(spanish: false).contains("Do not operate"))
        XCTAssertTrue(defective.report(spanish: true).contains("No operar"))
        XCTAssertTrue(defective.report(spanish: false).contains("billing suspension not confirmed"))
    }
    func testRoundTrip() throws {
        let original = record(allChecked)
        let decoded = try JSONDecoder().decode(Inspection.self, from: JSONEncoder().encode(original))
        XCTAssertEqual(decoded.id, original.id)
        XCTAssertEqual(decoded.checks, original.checks)
        XCTAssertTrue(decoded.complete)
    }
}
