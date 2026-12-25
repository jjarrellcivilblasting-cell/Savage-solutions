import XCTest
@testable import SavageSolutions

final class JobsiteCoordinationTests: XCTestCase {
    func testOptionalModuleAndZoneIsolation() {
        let site = UUID()
        let otherSite = UUID()
        let upper = SiteArea(siteID: site, building: "3", floor: "2", zone: "2")
        let lower = SiteArea(siteID: site, building: "3", floor: "1", zone: "2")
        let unrelated = SiteArea(siteID: site, building: "3", floor: "1", zone: "4")
        let other = SiteArea(siteID: otherSite, building: "3", floor: "1", zone: "2")
        let now = Date(timeIntervalSince1970: 1000)
        let hazard = SiteHazard(id: UUID(), source: upper, affectedAreas: [lower],
            startsAt: now.addingTimeInterval(-100), endsAt: now.addingTimeInterval(-1),
            titleEnglish: "Overhead hot work", titleSpanish: "Trabajo en caliente arriba",
            clearedAt: nil)
        XCTAssertTrue(JobsiteCoordination().relevantHazards(at: lower, now: now, hazards: [hazard]).isEmpty)
        let module = JobsiteCoordination(enabled: true)
        XCTAssertEqual(module.relevantHazards(at: lower, now: now, hazards: [hazard]).map(\.id), [hazard.id])
        XCTAssertTrue(module.relevantHazards(at: unrelated, now: now, hazards: [hazard]).isEmpty)
        XCTAssertTrue(module.relevantHazards(at: other, now: now, hazards: [hazard]).isEmpty)
        let cleared = SiteHazard(id: UUID(), source: upper, affectedAreas: [lower],
            startsAt: now.addingTimeInterval(-100), endsAt: nil,
            titleEnglish: "Overhead hot work", titleSpanish: "Trabajo en caliente arriba",
            clearedAt: now)
        XCTAssertTrue(module.relevantHazards(at: lower, now: now, hazards: [cleared]).isEmpty)
    }
}
