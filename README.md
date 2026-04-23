# Private Journal

A privacy-first, offline-first personal journaling mobile app built with Flutter. Store your thoughts securely on your device with no cloud dependencies, no ads, and no tracking.

## Features

### Core Functionality
- **Offline-First Architecture**: Works completely without internet connection
- **Local Database**: Uses Drift (SQLite) for reliable local storage
- **Rich Text Editor**: Write journal entries with formatting support
- **Full CRUD Operations**: Create, read, update, and delete journal entries

### Journal Entry Features
- **Mood Tracking**: Track your mood with each entry
- **Tag Organization**: Organize entries with custom tags
- **Photo Attachments**: Add photos to your journal entries
- **Voice Notes**: Record and attach voice memos
- **Favorites**: Mark important entries as favorites
- **Location & Weather**: Optional location and weather data
- **Full-Text Search**: Search across all your journal entries

### Views & Navigation
- **Home Screen**: Browse all journal entries
- **Calendar View**: View entries by date on a calendar
- **Timeline View**: Chronological timeline of entries
- **Mood History**: Visual mood tracking and analytics
- **Entry Detail**: Full view of individual entries

### Security & Privacy
- **Biometric Authentication**: Fingerprint/Face ID support
- **PIN Lock**: 4-digit PIN fallback
- **App Lock**: Require authentication to open the app
- **Local Encryption**: Optional database encryption
- **No Cloud Sync**: All data stays on your device
- **No Analytics**: No tracking or data collection

### Data Management
- **Export Options**:
  - Markdown (.md)
  - JSON backup
  - ZIP archive (with attachments)
  - PDF printable journal
- **Import/Restore**: Restore from JSON backups
- **Theme Support**: Light, dark, and system themes

## Tech Stack

### Core
- **Flutter**: Cross-platform mobile framework
- **Dart**: Programming language
- **Riverpod**: State management
- **GoRouter**: Navigation

### Database
- **Drift**: Type-safe SQLite database
- **SQLite3**: Local database engine

### UI/UX
- **Material Design 3**: Modern UI components
- **Adaptive Theme**: Theme switching
- **Flutter Quill**: Rich text editor
- **Table Calendar**: Calendar widget

### Security
- **Local Auth**: Biometric authentication
- **Flutter Secure Storage**: Secure key storage
- **Encrypt**: AES encryption

### Media
- **Image Picker**: Photo selection
- **Record**: Audio recording
- **Just Audio**: Audio playback

### Utilities
- **Path Provider**: File system access
- **Permission Handler**: Runtime permissions
- **Geolocator**: Location services
- **PDF**: PDF generation
- **Archive**: ZIP file handling
- **Share Plus**: File sharing

## Project Structure

```
lib/
├── core/
│   ├── constants/       # App constants and configurations
│   ├── providers/       # Riverpod providers
│   ├── router/          # GoRouter configuration
│   ├── theme/           # App theming
│   └── utils/           # Utility functions
├── features/
│   ├── auth/            # Authentication screens
│   ├── journal/         # Journal entry screens
│   ├── settings/        # Settings screen
│   ├── export/          # Export functionality
│   └── backup/          # Import/restore functionality
├── services/            # Business logic services
├── database/            # Drift database setup
├── widgets/             # Reusable widgets
└── main.dart            # App entry point
```

## Getting Started

### Prerequisites
- Flutter SDK (3.11.5 or higher)
- Dart SDK
- Android Studio / Xcode (for mobile builds)
- Git

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd journal_app
```

2. Install dependencies:
```bash
flutter pub get
```

3. Generate Drift database code:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. Run the app:
```bash
flutter run
```

## Building for Production

### Android APK (Unsigned)
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

### iOS IPA (Unsigned)
```bash
flutter build ios --release
```
Then use Xcode to archive and export without signing.

## Database Schema

### Journal Entries
- `id`: Unique identifier
- `title`: Entry title
- `content`: Rich text content
- `mood`: Mood selection
- `tags`: JSON array of tags
- `createdAt`: Creation timestamp
- `updatedAt`: Last update timestamp
- `images`: JSON array of image paths
- `audioNote`: Path to audio file
- `isFavorite`: Favorite flag
- `weather`: Optional weather data
- `location`: Optional location data

### Settings
- `id`: Unique identifier
- `key`: Setting key
- `value`: Setting value

## Architecture

### State Management
- Uses Riverpod for reactive state management
- Providers for database, authentication, and settings
- Stream-based updates for real-time data

### Navigation
- GoRouter for declarative routing
- Type-safe route parameters
- Deep linking support

### Database
- Drift ORM for type-safe database operations
- Migration support for schema updates
- Offline-first with local SQLite

### Security
- Biometric authentication via Local Auth
- Secure storage via Flutter Secure Storage
- Optional AES encryption for sensitive data

## Development

### Code Style
- Follow Flutter/Dart style guidelines
- Use meaningful variable names
- Add comments for complex logic
- Keep functions focused and small

### Testing
```bash
flutter test
```

### Linting
```bash
flutter analyze
```

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Privacy Policy

This app is designed with privacy as a core principle:
- No data is sent to any server
- All data is stored locally on your device
- No analytics or tracking
- No ads
- No account registration required
- You are in full control of your data

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Future Enhancements

- Cloud sync (optional, with vendor lock-in prevention)
- Relationship memory timeline
- Couple shared journal mode
- Letter to future self
- Anniversary reminders
- Habit tracker integration
- AI reflection prompts (local-first)
- Widgets for home screen
- More export formats
- Advanced mood analytics

## Support

For issues, questions, or suggestions, please open an issue on the repository.

## Acknowledgments

- Built with [Flutter](https://flutter.dev/)
- Icons by [Material Design](https://material.io/)
- Database powered by [Drift](https://drift.simonbinder.eu/)
