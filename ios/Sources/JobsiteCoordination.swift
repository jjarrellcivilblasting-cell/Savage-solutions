import Foundation

// Optional coordination domain model. No live location collection or messaging.
// A trusted server must enforce membership and validate zone IDs before field use.
struct SiteArea: Hashable, Codable {
    let siteID: UUID
    let building: String
    let floor: String
    let zone: String
}

struct SiteHazard: Identifiable, Codable {
    let id: UUID
    let source: SiteArea
    // Explicitly mapped by authorized site personnel, including levels below.
    let affectedAreas: Set<SiteArea>
    let startsAt: Date
    // A nil end time means unresolved / open-ended.
    let endsAt: Date?
    let titleEnglish: String
    let titleSpanish: String
    let clearedAt: Date?
}

struct JobsiteCoordination {
    // Disabled by default. This is a local relevance filter, not authorization
    // or a safety clearance engine. Only pass server-authorized records.
    var enabled = false

    func relevantHazards(at area: SiteArea, now: Date, hazards: [SiteHazard]) -> [SiteHazard] {
        guard enabled else { return [] }
        return hazards.filter { hazard in
            guard hazard.source.siteID == area.siteID,
                  hazard.startsAt <= now else { return false }
            if let clearance = hazard.clearedAt, clearance <= now { return false }
            // Do not suppress an unresolved hazard merely because its planned
            // end time passed. Authorized clearance is a separate event.
            return hazard.source == area || hazard.affectedAreas.contains(area)
        }.sorted { lhs, rhs in
            if lhs.startsAt == rhs.startsAt { return lhs.id.uuidString < rhs.id.uuidString }
            return lhs.startsAt < rhs.startsAt
        }
    }
}
