# TaskApp for iOS

A SwiftUI-based iOS app that lets sales and marketing teams create, be reminded of, and complete tasks while syncing with HubSpot CRM and Microsoft 365. Project metadata is defined with an XcodeGen `project.yml` so you can quickly generate an Xcode project for builds or App Store/TestFlight distribution.

## Features
- Task creation with category, due date, linked contact, and reminder scheduling.
- In-app completion toggles and reminder management.
- HubSpot CRM task/contact sync (using a personal access token).
- Microsoft 365 task and contact sync through the Microsoft Graph API.

## Project layout
- `TaskApp/Sources` – SwiftUI app, models, view models, and services.
- `TaskApp/Resources` – Info.plist and assets (add your own icons to `AppIcon.appiconset`).
- `TaskApp/project.yml` – XcodeGen manifest used to build `TaskApp.xcodeproj`.

## Getting started
1. Install [XcodeGen](https://github.com/yonaskolb/XcodeGen) if you do not already have it (`brew install xcodegen`).
2. Generate the Xcode project:
   ```bash
   cd TaskApp
   xcodegen generate
   ```
3. Open `TaskApp.xcodeproj` in Xcode, set your signing team, and run on an iOS device or simulator.
4. Add environment variables for API access in your scheme (Edit Scheme → Run → Arguments → Environment):
   - `HUBSPOT_TOKEN` – HubSpot Private App access token
   - `MICROSOFT_TOKEN` – Microsoft Graph access token with To Do, Contacts, and Notifications permissions

## Notes on integrations
- Networking calls are intentionally lightweight and rely on app-level tokens. For production, add OAuth flows and secure storage (Keychain) for tokens.
- Reminder scheduling uses `UNUserNotificationCenter`; ensure notification permissions are granted when prompted.
- Error handling is minimal for brevity. Consider extending the services to surface sync results in the UI.
