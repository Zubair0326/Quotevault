# QuoteVault

A beautiful, feature-rich quote discovery and collection app built with Flutter and GetX.

## Features

✅ **Authentication & User Accounts**
- Email/password sign up and login
- Password reset functionality
- Persistent sessions
- User profile management

✅ **Quote Browsing & Discovery**
- Infinite scroll quote feed
- 5 categories: Motivation, Love, Success, Wisdom, Humor
- Search by keyword and author
- Pull-to-refresh
- Beautiful loading and empty states

✅ **Favorites & Collections**
- Save quotes to favorites
- Create custom collections
- Cloud sync across devices
- Organize quotes by collections

✅ **Daily Quote & Notifications**
- Daily quote of the day
- Local push notifications
- Customizable notification time

✅ **Sharing & Export**
- Share quotes as text
- Generate beautiful quote cards
- 3 card styles: Minimal, Gradient, Elegant
- Save cards to device

✅ **Personalization**
- Light/Dark mode
- 5 accent colors
- 3 font sizes
- Settings sync

✅ **Code Quality**
- Clean GetX architecture
- Separation of concerns
- Comprehensive error handling
- Modern UI design

## Setup Instructions

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Supabase account

### 1. Clone the Repository
````bash
git clone <repository-url>
cd quotevault
````

### 2. Install Dependencies
````bash
flutter pub get
````

### 3. Setup Supabase

1. Create a project at [supabase.com](https://supabase.com)
2. Run the SQL schema from the documentation in your Supabase SQL editor
3. Get your project URL and anon key from Settings > API

### 4. Configure Supabase

Update `lib/main.dart` with your Supabase credentials:
````dart
await Supabase.initialize(
  url: 'YOUR_SUPABASE_URL',
  anonKey: 'YOUR_SUPABASE_ANON_KEY',
);
````

### 5. Seed Database

Run the sample data SQL commands in your Supabase SQL editor to populate quotes.

### 6. Run the App
````bash
flutter run
````

## Project Structure
