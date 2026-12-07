# tale_mark

TaleMark is a Flutter reading tracker connected to the Laravel API in
`C:\laragon\www\TaleMark_backend`.

## Backend connection

The app uses the backend API for registration, login, Google login, logout,
book search (`GET /api/books/search`), and library book data. Opening a book
detail screen creates its authenticated `/api/library` entry if it does not
exist, then persists its status, reading progress, rating, and quotes. The
default API URL is
`http://192.168.1.5:8000/api`. Override it at run time when using a different
host:

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
```

Use `10.0.2.2` for the Android emulator. For a physical phone, use the computer's
LAN IP address and ensure the backend is listening on the network interface.
The manual add-book form is not yet connected to the library API.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
