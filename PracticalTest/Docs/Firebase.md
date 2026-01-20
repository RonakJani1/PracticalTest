# Firebase setup (Firestore + optional FCM push)

Firestore sync can be done on Firebase free tier.
Push notifications usually require Apple Developer Program + APNs configuration.

## 1) Create Firebase project + Firestore
1. Firebase Console → Add project
2. Build → Firestore Database → Create database

## 2) Add your macOS app
1. Project Settings → Your apps → Add app → macOS
2. Use your Bundle ID (e.g. `demo.PracticalTest`)
3. Download `GoogleService-Info.plist`
4. Add it to Xcode target (ensure target membership enabled)

## 3) Add SPM packages
- FirebaseCore
- FirebaseFirestore
- (Optional) FirebaseMessaging

## 4) macOS sandbox capabilities
Xcode → Target → Signing & Capabilities:
- App Sandbox → enable **Outgoing Connections (Client)** (Firestore + Ollama HTTP)
- Push Notifications (only if testing real push)

## 5) Firestore data model
Write one doc per sync batch:

`users/{userId}/batches/{batchId}`
- batchId (string)
- userId (string)
- count (number)
- createdAt (number)
- events (array of maps: {id, value, timestamp})

Optional token storage:
`users/{userId}/deviceTokens/{token}`

## 6) Security rules
If you are NOT using Firebase Auth, you cannot strongly secure per-user data.
For the assignment, document the limitation and avoid leaving global read/write enabled for anything beyond testing.

## 7) Push notifications (optional)
To test real push:
- Create APNs key/cert in Apple Developer
- Upload APNs key in Firebase Cloud Messaging settings
- Use a Cloud Function trigger on new batch doc to send FCM
