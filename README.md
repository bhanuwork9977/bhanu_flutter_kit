# bhanu_flutter_kit

A modular, production-ready Flutter developer toolkit designed to reduce boilerplate across personal, client, and enterprise apps.

## Features

- **Logger (`AppLogger`)**: Structured logging with API request/response tracking.
- **Network (`ApiClient`, `ApiException`)**: Dio-based HTTP client with token injection, retry logic, and typed error mapping.
- **Storage (`LocalStorage`, `SecureStorage`)**: Clean wrappers over `SharedPreferences` and `FlutterSecureStorage`.
- **Validators (`AppValidators`)**: Reusable form validators (`required`, `email`, `phone`, `password`, `url`, `minLength`, `maxLength`, `combine`).
- **Helpers (`AppHelpers`, `StringExtensions`)**: Date/time formatting, `timeAgo`, currency/compact numbers, string extensions, `Debouncer`, and `Throttler`.
- **Connectivity (`ConnectivityService`)**: Real-time network status checks and change streams.
- **Theme (`AppColors`, `AppTokens`, `AppTheme`)**: Configurable Material 3 light & dark themes with design tokens.
- **UI Components (`AppButton`, `AppTextField`, `AppLoadingIndicator`, `AppEmptyState`, `AppErrorState`, `AppFeedback`)**: Reusable loading-safe buttons, password-toggle inputs, state views, SnackBars, dialogs, and bottom sheets.
- **Device & App Info (`AppInfoService`, `DeviceInfoService`)**: Cross-platform app version and device metadata helpers.

## Getting Started

Add `bhanu_flutter_kit` to your `pubspec.yaml`:

```yaml
dependencies:
  bhanu_flutter_kit: ^0.1.0
