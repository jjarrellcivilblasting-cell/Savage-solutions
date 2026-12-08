# Jobsite-specific coordination and location-assisted check-in

Status: product requirements only; not implemented or deployed.

- General contractor creates a shared project and invites authorized subcontractors. Use a stable project ID and shared building, floor, zone and work-area identifiers, not separate project copies for each company.
- Workers and supervisors select their active project each shift. With explicit location permission, suggest authorized nearby jobsites using configured site boundaries; require confirmation, especially where sites overlap or GPS is inaccurate. Offer manual selection, site code or QR check-in without location permission. No continuous tracking by default.
- Confirm building, floor, zone and work area separately; GPS alone cannot reliably determine indoor zones or levels. Allow reassignment when work moves during the day and refresh relevant alerts.
- Each trade publishes planned work, active time windows, hazard locations, potentially affected adjacent/above/below zones, controls and responsible contact. A designated safety coordinator reviews conflicts, clearance and changes; unknown conditions remain unknown.
- Send relevant bilingual alerts to affected authorized workers and subcontractor supervisors, including for overhead hot work, lifting, excavation and other overlapping activities. Example: overhead welding in Building 3, Zone 2 may affect workers below. Require explicit acknowledgement where appropriate; notification delivery is not proof of awareness or clearance.
- Provide site-wide emergency and weather notifications through authorized site personnel, with an in-app inbox and offline/stale status. Never substitute the app for physical barricades, permits, direct coordination, stop-work procedures, or emergency systems.
- Share only necessary site safety data between companies; isolate payroll, private reports and personnel data. Use employer-approved consent, retention and access policies.
- Validate overlapping zones, floor ambiguity, changed assignments, denied location, incorrect site selection, offline devices, missed notifications, and unresolved hazards before field deployment.
