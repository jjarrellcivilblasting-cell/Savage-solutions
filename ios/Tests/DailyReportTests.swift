import XCTest
@testable import SavageSolutions

final class DailyReportTests: XCTestCase {
    func testRequiredFieldsAndMissingValues() {
        var report = DailyReport()
        XCTAssertFalse(report.ready)
        report.project = "Test project"
        report.trade = "Concrete"
        report.work = "Placed test section"
        XCTAssertTrue(report.ready)
        let english = report.text(spanish: false, photoCount: 2)
        XCTAssertTrue(english.contains("Placed test section"))
        XCTAssertTrue(english.contains("Not recorded"))
        XCTAssertTrue(english.contains("Photo attachments\n2"))
        XCTAssertTrue(report.text(spanish: true, photoCount: 0).contains("No registrado"))
        report.work = "  "
        XCTAssertFalse(report.ready)
    }
}
