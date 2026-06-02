# OneClick ID - Secure Document Vault

A Flutter application for securely storing and organizing personal identification documents (passport, driving license, national ID, etc.) on your device.

## Features

- 📸 **Image Import**: Import documents from your device gallery
- 📄 **PDF Support**: Support for PDF documents with page preview
- 🗂️ **Categorized Storage**: Organize documents by category (Passport, Driving Licence, BRP/Residence, National ID, Certificates, Other)
- 🔒 **Secure Local Storage**: Documents stored locally on your device using Hive database
- 📱 **Cross-Platform**: Available for Android, iOS, Windows, macOS, and web
- 🆓 **Free Tier**: Store up to 4 documents for free (upgrade option for future releases)

## Getting Started

### Prerequisites

- Flutter SDK ^3.10.7
- Dart SDK (included with Flutter)

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd oneclick_id
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
  main.dart              # Main application file containing all screens and logic

test/
  doc_item_test.dart    # Unit tests for DocItem model
```

## Key Components

### HomeScreen
Displays document categories and counts. Users can tap on a category to view all documents in that category.

### CategoryListScreen
Shows all documents in a specific category in a list view. Users can preview or delete documents from here.

### AddDocumentScreen
Provides options to import documents:
- Import from gallery (images)
- Import PDF files

### PreviewScreen
Shows a preview of the selected document before saving. Users can:
- Preview images and PDFs
- Set a custom title
- Choose a category
- Save to vault

## Dependencies

- `flutter`: UI framework
- `image_picker`: ^1.2.2 - Pick images from device
- `file_picker`: ^11.0.2 - Pick files (PDFs) from device
- `hive`: ^2.2.3 - Local database
- `hive_flutter`: ^1.1.0 - Flutter integration for Hive
- `path_provider`: ^2.1.5 - Access device directories
- `pdfx`: ^2.9.2 - PDF viewing support
- `cupertino_icons`: ^1.0.9 - iOS-style icons

## Testing

Run unit tests:
```bash
flutter test
```

Current test coverage:
- DocItem model serialization/deserialization
- Default value handling
- Roundtrip data preservation

## Code Quality

Check for lint issues:
```bash
flutter analyze
```

## Future Enhancements

- Camera scanning for documents
- Full PDF rendering with swipe navigation
- Search functionality for quick document lookup
- Document encryption and passcode protection
- Cloud backup integration
- Premium subscription tier
- Document expiration notifications
- Document categorization by date added

## Security Considerations

- Documents are stored locally on the device
- No data is transmitted externally (all processing is local)
- File deletion is permanent
- Future versions will include encryption

## License

This project is private. All rights reserved.

## Support

For issues or feature requests, please contact the development team.
