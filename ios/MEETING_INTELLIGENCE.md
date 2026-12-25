# Company meeting intelligence

Status: proposed optional module; not implemented or deployed. Builds on the morning briefing workflow without delaying the initial supervisor pilot.

## Capture and review
- Authorized host selects company/project and meeting visibility, informs attendees, obtains required consent and explicitly starts/stops capture. Show a persistent recording indicator and allow pause/cancel. No ambient or background surveillance.
- Transcribe English, Spanish and mixed-language meetings. Retain original-language text and timestamps; make a reviewed translated version available.
- Use speaker diarization to distinguish Speaker 1, Speaker 2, etc. Do not assume labels identify named employees. Host can assign or correct names from an authorized attendee roster; mark ambiguous or overlapping speech as uncertain. No persistent voiceprints or biometric identification by default.
- Generate separate draft sections: concise summary, decisions, priorities, concerns, unresolved questions, follow-up actions with proposed owners and deadlines. Link important takeaways to source timestamp/segment; never invent assignments or deadlines. Distinguish proposed from agreed decisions.
- Host reviews names and takeaways, explicitly approves and selects authorized recipients. Export minutes and optionally create approved tasks for confirmed employees, with acknowledgement tracking.
- Company-private meetings are not automatically shared with other subcontractors on the same project. Use role and tenant access checks, explicit sharing, encryption, retention/deletion controls, and configurable audio retention. Keep secrets server-side. No paid processing until owner approval.

## Technical approach
- Use a provider-independent transcription and speaker-segmentation interface. Evaluate maintained multilingual transcription and diarization options before selecting a provider; do not depend on a retiring model.
- Begin with recorded meeting processing after stop; live captions and summaries are later enhancements. Handle offline capture, upload retries and partial failures explicitly.
- Test noisy jobsite audio, overlapping speakers, bilingual terminology, mislabeled speakers, unclear deadlines, consent cancellation, unauthorized access and accidental cross-company sharing.
- No recording, provider calls, uploads, notifications, or automatic task publishing are enabled by this specification.
