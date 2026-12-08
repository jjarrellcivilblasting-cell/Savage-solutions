# Savage Solutions — native iOS field pilot

Experimental branch, not deployed or submitted. This is a SwiftUI starting point for iOS 16+ that runs independently of the existing Node web beta. It does not yet contain the web beta's calculators or AI.

## Build on macOS

1. Install Xcode and XcodeGen (for example, with Homebrew: brew install xcodegen).
2. From this directory run xcodegen generate.
3. Open SavageSolutions.xcodeproj in Xcode and select the SavageSolutions scheme.
4. Select an iOS simulator and run. Use Product > Test to run the unit tests. Alternatively, choose an installed simulator and run xcodebuild test -project SavageSolutions.xcodeproj -scheme SavageSolutions -destination 'platform=iOS Simulator,name=YOUR_INSTALLED_SIMULATOR'.
5. For a physical iPhone, choose your signing team and a unique bundle identifier under Signing & Capabilities. The checked-in identifier is a placeholder; no distribution credentials are stored here.

## Included in the pilot source

- Native English/Spanish inspection form with six generic example check items, equipment identifier, operator, site and rental company fields.
- Required completed check results and defect notes, conservative stop-use warnings, device-local timestamped records with iOS file protection, manual sharing through the iOS share sheet, and local record deletion.
- Unit test source for validation, warning text and encoding round trips.

## Limitations and next steps

- The checklist is a demonstration only, not a complete or certified equipment inspection. Before field use, replace it with approved equipment-specific templates and authorized sign-off workflows.
- Operator names are typed labels, not authenticated identities. No individual accounts, GPS, camera capture, cloud sync, notification delivery, rental billing integrations, or live translation are connected.
- Manual sharing does not guarantee delivery. A defect flag does not physically lock equipment. A reported breakdown does not automatically suspend charges. No clearance or return-to-service function is implemented.
- Use synthetic records only until employer approval, retention/privacy policy, secure backend and role-based access are established. Do not enter company equipment or employee data into a public repository.
- Implement employer/employee accounts and tenant isolation on the backend, then connect the native app. Add photo evidence, approved recipient routing, delivery acknowledgments, downtime/billing status, then GPS timekeeping with explicit permissions.
- Build and run on real iPhones, test accessibility, validate storage behavior, add icons and privacy/support metadata, then sign and distribute through TestFlight after Apple enrollment. No native compile, simulator run, signing, or TestFlight release has been verified in the initial authoring environment.
