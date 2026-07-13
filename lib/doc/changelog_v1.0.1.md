# Audit POS Mobile

> Flutter application for Audit POS, inventory auditing, barcode scanning, and real-time synchronization.

---

## Current Version

| Item | Value |
> |------|-------|
| App Version | 1.0.0 |
| Build | +1 |

---

## Project Stack

- Flutter
- Riverpod
- Dio
- WebSocket
- Flutter Secure Storage
- GoRouter
- Mobile Scanner
- ZiCore

---

## Project Modules

## Authentication

- Login
- Authentication Service

## Network

- Server Configuration
- API Client
- WebSocket
- Secure Storage

## Dashboard

- Dashboard Screen

## Audit

- Audit Items
- Audit Sessions
- Audit Session History
- Audit Confirmation

## Products

- Product Listing
- Add Product

## Barcode Scanner

- Camera Scanner
- Manual Barcode Entry

## QR Pairing

- POS Pairing
- QR Configuration

---

## Version History

## Build +2 (Current)

### 🚧 In Progress

- Embedded Laravel POS
- WebView Screen
- Server Entry Screen
- Desktop / Tablet / Mobile Preview
- Responsive Testing Mode

---

## Build +1

### Added

- Product Module
- QR Pairing
- Barcode Scanner
- Audit Improvements
- Production Environment
- Login Improvements

### Fixed

- WebSocket Status
- Connection Handling
- Audit Session Issues

---

## Initial Release

> Added

- Authentication
- Dashboard
- Audit Module
- Session History
- API Integration

---

## TODO

- WebView Module
- Responsive Preview
- Better Error Handling
- Offline Mode
- Background Sync
- Crash Reporting

---

## Folder Structure

```text
lib/
├── bar_code_scanner/
├── chat/
├── shell/
├── doc/
└── main.dart
```

---

## Developer Notes

- Keep business logic inside Providers.
- Use DioClient for all APIs.
- Use ZiCore widgets whenever possible.
- Do not call APIs directly from UI.
- Keep networking centralized.
- Update this file after every completed build.
