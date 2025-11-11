# Cleany Cleany House - Housekeeper Booking App

A Flutter mobile application for booking housekeeping services around Mae Fah Luang University area.

## Features

- 🔐 User Authentication (Firebase Auth)
- 📅 Easy Booking System
- 💳 QR Payment Integration (PromptPay)
- 📧 Email Notifications (Google Apps Script)
- 👤 User Profile Management
- 📱 Clean, User-Friendly UI

## Tech Stack

- **Frontend**: Flutter
- **Backend**: Firebase (Authentication, Firestore, Storage)
- **Email Service**: Google Apps Script
- **Payment**: Thai QR Payment (PromptPay)

## Project Structure

```
lib/
├── config/
│   └── theme.dart                 # App theme and colors
├── models/
│   ├── user_model.dart           # User data model
│   └── booking_model.dart        # Booking data model
├── services/
│   ├── auth_service.dart         # Firebase authentication
│   ├── booking_service.dart      # Booking operations
│   └── email_service.dart        # Email notifications
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart     # Login page
│   │   └── register_screen.dart  # Registration page
│   ├── home/
│   │   └── home_screen.dart      # Home screen
│   ├── booking/
│   │   └── booking_screen.dart   # Booking form
│   ├── payment/
│   │   └── payment_screen.dart   # Payment & QR code
│   └── account/
│       └── account_screen.dart   # User profile
└── main.dart                      # App entry point
```

## Setup Instructions

### 1. Prerequisites

- Flutter SDK (>=3.9.2)
- Firebase account
- Google account (for Apps Script)

### 2. Firebase Setup

1. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/)

2. Add Android/iOS apps to your Firebase project

3. Download and add configuration files:
   - Android: `google-services.json` → `android/app/`
   - iOS: `GoogleService-Info.plist` → `ios/Runner/`

4. Enable Firebase services:
   - **Authentication**: Enable Email/Password sign-in
   - **Firestore Database**: Create database in production mode
   - **Storage**: Enable Firebase Storage

5. Firestore Security Rules:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Bookings collection
    match /bookings/{bookingId} {
      allow create: if request.auth != null;
      allow read: if request.auth != null && 
                     (resource.data.userId == request.auth.uid || 
                      request.auth.token.admin == true);
      allow update: if request.auth != null &&
                       (resource.data.userId == request.auth.uid ||
                        request.auth.token.admin == true);
    }
  }
}
```

6. Storage Security Rules:
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /payment_receipts/{bookingId}/{fileName} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
                      request.resource.size < 5 * 1024 * 1024 &&
                      request.resource.contentType.matches('image/.*');
    }
  }
}
```

### 3. Google Apps Script Setup

See `google-apps-script/Code.gs` for the email service implementation.

1. Go to [Google Apps Script](https://script.google.com/)
2. Create a new project and paste the code from `google-apps-script/Code.gs`
3. Deploy as Web App (Execute as: Me, Access: Anyone)
4. Copy the Web App URL
5. Update URL in `lib/services/email_service.dart`

### 4. Install Dependencies

```bash
flutter pub get
```

### 5. Run the App

```bash
flutter run
```

## Firebase Data Structure

### Users Collection
```javascript
users/{userId}
├── uid: string
├── username: string
├── email: string
├── phoneNumber: string (optional)
└── profileImageUrl: string (optional)
```

### Bookings Collection
```javascript
bookings/{bookingId}
├── userId: string
├── bookerName: string
├── email: string
├── phoneNumber: string
├── address: string
├── dateTime: timestamp
├── timeSlot: string
├── cleanerGenderPreference: string
├── totalPrice: number
├── paymentReceiptUrl: string (optional)
├── status: string (pending/confirmed/completed/cancelled)
├── assignedCleanerName: string (optional)
├── assignedCleanerImageUrl: string (optional)
└── createdAt: timestamp
```

## App Flow

1. **Authentication**: User registers or logs in
2. **Home**: User views home screen with booking button
3. **Booking**: User fills booking form (date, time, details, preferences)
4. **Payment**: User scans QR code, pays, and uploads receipt
5. **Confirmation**: Booking is created and confirmation email is sent
6. **Account**: User views booking details and assigned cleaner

## Color Scheme

- Primary Beige: `#F5F1E8`
- Primary Brown: `#B8956A`
- Dark Brown: `#8B7355`
- Light Brown: `#D4C4A8`
- Text Dark: `#5C4A3A`
- Text Light: `#8B7355`

## Support

For issues or questions, please contact the development team.

## License

This project is for educational purposes as part of Mae Fah Luang University coursework.

