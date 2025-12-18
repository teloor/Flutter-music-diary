# Music Diary - Firebase Integration

## Project Overview

This is a Flutter application for tracking music diary entries, integrated with Firebase for authentication, analytics, and crash reporting. Created for Laboratory Work #4 - Cross-Platform Programming course.

## ✅ Implemented Features

1. **Firebase Authentication**
   - Email/Password registration and login
   - Google Sign-In integration
   - Form validation with real-time error messages
   - User-friendly error handling
   - Logout functionality

2. **Firebase Analytics**
   - Custom event tracking
   - Screen view monitoring
   - Navigation observer

3. **Firebase Crashlytics**
   - Automatic crash reporting
   - Non-fatal error logging
   - Test methods for validation

4. **Architecture**
   - Repository pattern for auth
   - Service classes for Analytics/Crashlytics
   - Centralized string constants
   - Clean code separation

## Quick Start

### 1. Install Dependencies
```powershell
flutter pub get
```

### 2. Configure Firebase (REQUIRED)
```powershell
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Login to Firebase
firebase login

# Configure your project
flutterfire configure
```

### 3. Enable Auth in Firebase Console
- Go to Firebase Console → Authentication
- Enable Email/Password
- Enable Google Sign-In

### 4. Run the App
```powershell
flutter run
```

## Documentation

- **FIREBASE_SETUP_GUIDE.md** - Complete setup instructions
- **QUICK_START.md** - Quick reference guide  
- **LAB_CODE_EXAMPLES.md** - All code snippets for lab report

## Project Structure

```
lib/
├── constants/app_strings.dart       # String constants
├── repositories/auth_repository.dart # Auth logic
├── services/                         # Analytics & Crashlytics
├── screens/                          # UI screens
├── widgets/                          # Reusable widgets
└── main.dart                         # Entry point
```

## Key Features for Lab Report

✅ Firebase initialization with `Firebase.initializeApp()`  
✅ Analytics custom events  
✅ Crashlytics fatal & non-fatal errors  
✅ AuthRepository with signUp/signIn/signInWithGoogle  
✅ AppStrings constants class  
✅ Form validation with GlobalKey  
✅ Email/password validators  
✅ Error handling with FirebaseAuthException  
✅ User-friendly Ukrainian error messages

## Testing

Access Firebase Testing screen from home menu → "Firebase Testing"

- Test Analytics events
- Test Crashlytics crashes
- Test authentication flows

## Dependencies

```yaml
firebase_core: ^3.15.2
firebase_auth: ^5.7.0
firebase_analytics: ^11.6.0
firebase_crashlytics: ^4.3.10
google_sign_in: ^6.3.0
```

## Lab Report Checklist

- [ ] Run `flutterfire configure`
- [ ] Enable auth methods in Firebase Console
- [ ] Test all authentication scenarios
- [ ] Capture screenshots
- [ ] Document error handling
- [ ] Include code examples from LAB_CODE_EXAMPLES.md

---

**Created for:** Laboratory Work #4 - Cross-Platform Programming  
**Date:** October 2025
