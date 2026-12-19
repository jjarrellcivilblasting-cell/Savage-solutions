# Field Operations Pilot — Savage Solutions

Status: implementation branch, **not yet production ready**.

## Pilot audience
Joshua (crew), Oscar (foreman, Android), Humberto (engineer), plus invited crew members. Mobile browser first, iOS and Android compatible.

## First usable workflow
1. Supervisor chooses project, building/zone, date, and language.
2. Supervisor records a morning meeting only after notifying participants and obtaining required consent. Capture transcript, with clear recording state and deletion control.
3. Generate a **draft** bilingual English/Spanish meeting summary with tasks, owners, safety concerns and unresolved questions. Never assume an uncertain assignee.
4. Supervisor edits and approves before any crew notification.
5. Crew views assigned tasks and can mark progress; supervisor can reassign and close.
6. Crew adds notes and optional photos. Photos remain private drafts until explicitly selected for a report.
7. Supervisor previews, edits and exports a bilingual PDF daily report; submission to company systems is a separate explicit action.

## Privacy and safety requirements
- Authenticated users, project-based authorization, audit trail for assignments and approvals.
- Recording consent and retention controls; no background recording.
- No automatic Procore or HQ photo upload.
- Treat AI output as a draft, never as verified attendance, safety clearance, or engineering approval.
- Offline and connection-loss behavior must be tested on iPhone and Android.

## Acceptance criteria
- Oscar can create a meeting draft, review English and Spanish, and assign a task without duplicate questions.
- Joshua sees only his assigned project tasks; Humberto can review engineering-related items with an explicit role.
- Unapproved photos are absent from exported reports.
- PDF export works on both iPhone Safari and Android Chrome.
- Test cases cover missing transcript, uncertain names, edits, consent, permissions, and failed network requests.

## Release gates
Implementation, automated tests, hands-on mobile testing, private-beta security review, deployment, then Apple signing/TestFlight if a native wrapper is chosen. Do not enable paid AI without owner approval and provider-side spend controls.
