---
name: firebase-firestore-schema-validation
description: >-
  Official procedure for designing, modeling, and validating Cloud Firestore
  collections, composite indexes, and security rules for mobile applications.
---

# Firebase Firestore Schema Validation & Rules Testing

This skill provides step-by-step procedures for modeling Cloud Firestore data hierarchies, validating security rule assertions, and deploying rules safely.

## When to Use
Use this skill when:
- Defining new Firestore collections (e.g., `decks`, `flashcards`, `study_rooms`).
- Writing or verifying `firestore.rules` for tenant isolation.
- Setting up composite query indexes for compound filtering.
- Running the local Firebase Emulator Suite to test security assertions.

---

## Procedures

### 1. Document Schema Standard
For StudyBuddy AI, use subcollections for strictly bounded user data, and root collections for shared peer spaces:
- `/users/{userId}`: User profile, settings, study streak metrics.
- `/users/{userId}/decks/{deckId}`: Flashcard decks owned by user.
- `/users/{userId}/decks/{deckId}/cards/{cardId}`: Individual cards with SM-2 state.
- `/study_rooms/{roomId}`: Active collaborative study halls.

### 2. Validating Security Rules
Verify that read/write access is restricted to the authenticated document owner:
```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /study_rooms/{roomId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && resource.data.hostUid == request.auth.uid;
    }
  }
}
```

### 3. Testing with Firebase Emulator
Run the local emulator to test security rules without touching production data:
```bash
npx firebase-tools emulators:start --only firestore
```
