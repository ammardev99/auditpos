# Audit POS Mobile

> Flutter application for Audit POS, inventory auditing, barcode scanning, and real-time synchronization.

---

## Changelog

## Billing Compatible v1.2.2

**Date:** 13 July 2026

### ✨ New Features

#### POS WebView Integration

- Added embedded WebView to access Laravel Billing POS directly from the mobile application.
- Added secure JavaScript-enabled WebView configuration.
- Added custom desktop browser User-Agent for improved website compatibility.
- Added WebView refresh support.
- Added browser back navigation.
- Added "Back to App" action to exit the WebView.

#### POS Connection

- Added new **Connect POS** screen.
- Users can connect to a Billing POS server by scanning a QR Code.
- Automatic POS URL generation.
  - Supports:
    - `192.168.1.18/billingb`
    - `http://192.168.1.18/billingb`
    - Automatically appends `/index.php` when required.
- Added URL validation before opening the WebView.
- Added POS Found confirmation dialog.
- Added Invalid QR dialog.

#### Responsive Preview

- Added Desktop view preset.
- Added Tablet view preset.
- Added Mobile view preset.
- Added Zoom In.
- Added Zoom Out.
- Added Reset Zoom.
- Zoom percentage indicator.

#### Mobile Barcode Bridge

- Added native barcode scanner inside WebView.
- Barcode can now be injected into the currently focused HTML input.
- Automatically simulates the Enter key after writing the barcode.
- Enables Laravel POS barcode scanning without modifying the web application.

#### UI Improvements

- Added floating Settings menu.
- Added floating Barcode Scanner button.
- Improved navigation flow between Flutter and Laravel POS.

---

## Project Structure

### New Folder

lib/shell/connect_system/

### New Files

connect_pos_screen.dart
webview_screen.dart

### Documentation

lib/doc/changelog.md

---

## Dependencies

### Added

```yaml
webview_flutter
```

---

## Internal Improvements

- Refactored WebView controller logic.
- Simplified zoom management.
- Improved barcode injection reliability.
- Improved URL normalization.
- Added reusable helper methods.
- Cleaned navigation flow.
- General code cleanup and optimization.

---

## Compatibility

- Laravel Billing POS
- XAMPP Local Server
- Local Network (WiFi)
- Android

---

## Next Version (Build +3)

### Planned

- Save last connected server automatically.
- Connection health check before opening POS.
- WebView download support.
- Native printing bridge.
- Native file picker bridge.
- Camera upload support.
- Flutter ↔ JavaScript communication bridge.
- Device information panel.
- Better WebView menu UI.
- Offline connection detection.
