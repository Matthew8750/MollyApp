# Molly

Molly is a native SwiftUI iPhone app for families to track whether their dogs have been fed.

## Current MVP

- Create a family and become its host
- Join an existing family with a short code
- Add and remove dogs
- Host-managed family members
- Once-daily feeding status with local-midnight reset
- Feeding history
- Native NFC deep-link handling
- Notification permission scaffolding

## Development

Open `MollyNative.xcodeproj` in Xcode and run the shared `MollyNative` scheme.

Bundle identifier: `com.matthewrobinson.molly`

Minimum iOS version: iOS 17

## Before App Store submission

- Connect Firestore for cross-device family syncing
- Configure APNs/Firebase Cloud Messaging for family notifications
- Configure the production Universal Link used by NFC tags
- Add privacy policy and support URLs
- Complete real-device testing
- Capture App Store screenshots
- Archive with the current App Store-required Xcode SDK
