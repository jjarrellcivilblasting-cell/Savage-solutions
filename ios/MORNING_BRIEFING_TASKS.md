# Morning briefing and task progress — pilot requirements

Status: proposed design; no live recording, notifications, photo upload, or authenticated employee accounts are implemented by this document.

## Supervisor morning meeting
- Supervisor selects the jobsite and explicitly starts the briefing capture on the iPad. Show recording state, obtain required permissions and participant notice/consent; stop capture when the meeting ends.
- Transcribe English and Spanish, including mixed-language discussion. Extract the day's priorities, safety reminders, named assignments, locations and task dependencies; produce English and Spanish drafts.
- Resolve names and nicknames to stable employee IDs using the selected jobsite's authorized clock-in roster. A clock-in is not proof of physical presence; never guess between duplicate or uncertain matches. Supervisor resolves missing names and approves or corrects all assignments and safety-critical wording.
- Example: "Flaco and Antonio — footing wall — east side." Publish one shared task with both employees assigned; each receives an individual notification in their preferred language. No tasks are sent before supervisor approval.
- If an employee misses the briefing, they can see the approved plan and acknowledge receipt later.

## Employee task workflow
- My Tasks shows only authorized assignments for the selected jobsite, in priority/dependency order, with location and instructions in the employee's chosen language.
- Acknowledge, start, record progress, report blocked, and submit completion. Capture before/during/after photos as appropriate, with optional notes; require completion photos only when the supervisor's task template requires them.
- Each photo links to task ID, employee ID and capture/upload timestamps; support offline drafts and queued uploads with visible pending/failed status. Store images privately, strip location metadata unless needed and authorized, and enforce jobsite/tenant access on the server. Never commit real crew photos or records to the public repository.
- Shared assignments track each worker's contribution; one worker submitting a photo does not mark the entire crew task complete.
- Supervisor dashboard shows assigned, in progress, blocked, submitted for review, completed, and rejected/rework statuses, with audit history and authorized photos.
- After completion, offer the next already-approved assignment if dependencies are met. If none is ready, notify the supervisor that the worker is available. Never invent assignments or automatically authorize hazardous work.
- Supervisor can require review before marking a task complete; photo submission is documentation, not proof of quality or safety approval.

## Notification and privacy requirements
- Deliver via an authenticated backend, with APNs device registration, delivery attempts and in-app task inbox. Do not equate push acceptance with employee acknowledgment.
- Avoid employee names or sensitive job details on lock-screen previews by default. Use least-privilege role access, tenant isolation, retention/deletion settings, and audit logging.
- Keep audio/transcript retention configurable; do not record continuously or use unapproved voice identification. Do not use location tracking outside approved timekeeping scope.
- No paid AI requests or external messages until approved and configured.

## Acceptance checks
1. A bilingual briefing naming two workers creates one task with two confirmed recipients.
2. Ambiguous names or workers assigned to another site do not receive notifications.
3. Edited draft cannot publish without explicit supervisor approval.
4. Completion photo is associated with the correct task and employee, including after reconnecting.
5. Retried upload does not duplicate evidence or completion events.
6. One worker's completion does not close a shared task prematurely.
7. Blocked or review-required tasks do not silently release unsafe dependent work.
8. A worker sees the next eligible approved task, or a request-for-assignment state.
9. Unauthorized employee cannot read other jobsite photos or assignments.
10. English and Spanish versions preserve the approved task, location, and priority; uncertain safety details require clarification.
