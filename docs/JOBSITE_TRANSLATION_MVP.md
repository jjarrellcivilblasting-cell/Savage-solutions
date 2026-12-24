# Savage Solutions — Jobsite Communication MVP

## Existing product
The repository currently contains a Node/Render web beta, not an Expo native app. Preserve the current beta; build the jobsite communication feature separately and test before merging.

## First pilot: six-person construction crew
- English/Spanish language selection per worker.
- Push-to-talk with explicit microphone start/stop and visible muted status.
- Show original message and translated text; never pretend translation is verified when it fails.
- Recipient selection: one coworker or crew channel; no automatic broadcast.
- Text-message fallback when audio/network is unavailable.
- Messages labeled with speaker, language, timestamp, and delivery state.
- Clear notice before recording or transmitting voice; minimize retention and obtain crew consent.

## Milestones
1. Inspect existing server architecture and deployment before choosing integration.
2. Prototype responsive iPhone web UI for mic toggle, English/Spanish captions, and recipient choice using mock data; no real microphone capture or transmission yet.
3. Implement opt-in microphone capture, speech recognition, translation, and delivery with secure server-side credentials. Test noisy jobsite conditions and translation errors.
4. Add authentication, per-user authorization, channel membership, and retention controls before crew pilot.
5. Test on user's iPhone, then with Oscar and six crew members. Only after validation decide whether native Expo/TestFlight is needed.

## Release gates
- No API secrets in browser or repository.
- No claim of real-time voice or offline translation until verified on devices.
- No paid provider calls until cost approval and caps are configured.
- Existing production Render deployment remains unchanged pending testing and approval.
