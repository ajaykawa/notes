# Notes App - Flutter + Firebase + GetX

A professional notes application built with Flutter, Firebase, and GetX state management demonstrating authentication, CRUD operations, and offline handling.

## 🚀 Features

- **Authentication**
    - Email & Password Sign Up
    - Login with session persistence
    - Logout functionality
    - Auto-login after app restart

- **Notes Management (CRUD)**
    - Create notes with title and content
    - Edit existing notes
    - Delete notes with confirmation
    - View all user notes
    - Each note has: id, title, content, createdAt, updatedAt, userId

- **Additional Features**
    - **Search Notes**: Search by title or content (client-side)
    - **Offline Handling**: App doesn't crash when offline, shows offline indicator
    - **Colorful UI**: 6 gradient color options for notes
    - **Real-time Updates**: Notes sync in real-time using Firestore streams

- **Security**
    - Users can only access their own notes
    - User ID validation on all CRUD operations
    - Firebase Security Rules implemented

## 🛠 Tech Stack

- **Flutter** (3.0+)
- **Firebase**
    - Firebase Authentication
    - Cloud Firestore
- **GetX** - State Management, Routing, Dependency Injection
- **Google Fonts** - Typography
- **Connectivity Plus** - Network status detection

## 📁 Project Structure

# notes
