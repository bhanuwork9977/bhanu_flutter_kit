/// Function signature matching Flutter's `FormFieldValidator<String>`.
typedef StringValidator = String? Function(String? value);

/// Reusable form field validators for Flutter applications.
///
/// Every method returns `null` when valid, or an error message [String]
/// when validation fails.
class AppValidators {
  AppValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp _phoneDigitsRegex = RegExp(r'^\d+$');
  static final RegExp _uppercaseRegex = RegExp(r'[A-Z]');
  static final RegExp _lowercaseRegex = RegExp(r'[a-z]');
  static final RegExp _digitRegex = RegExp(r'\d');
  static final RegExp _specialCharRegex = RegExp(r'[!@#$%^&*(),.?":{}|<>]');

  /// Ensures the field is not null and not empty (after trimming).
  static String? required(
    String? value, {
    String message = 'This field is required.',
  }) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  /// Validates an email address format.
  static String? email(
    String? value, {
    bool isRequired = true,
    String requiredMessage = 'Email is required.',
    String invalidMessage = 'Enter a valid email address.',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return isRequired ? requiredMessage : null;
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return invalidMessage;
    }
    return null;
  }

  /// Validates a phone number containing only digits (ignores spaces/dashes).
  ///
  /// Defaults to 10-digit numbers. Pass [minLength] and [maxLength] for
  /// international or custom formats.
  static String? phone(
    String? value, {
    bool isRequired = true,
    int minLength = 10,
    int maxLength = 10,
    String requiredMessage = 'Phone number is required.',
    String invalidMessage = 'Enter a valid phone number.',
  }) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return isRequired ? requiredMessage : null;
    }

    final cleaned = raw.replaceAll(RegExp(r'[\s\-\+\(\)]'), '');
    if (!_phoneDigitsRegex.hasMatch(cleaned) ||
        cleaned.length < minLength ||
        cleaned.length > maxLength) {
      return invalidMessage;
    }
    return null;
  }

  /// Validates password strength based on configurable rules.
  static String? password(
    String? value, {
    bool isRequired = true,
    int minLength = 8,
    bool requireUppercase = true,
    bool requireLowercase = true,
    bool requireDigit = true,
    bool requireSpecialChar = false,
    String requiredMessage = 'Password is required.',
  }) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return isRequired ? requiredMessage : null;
    }
    if (raw.length < minLength) {
      return 'Password must be at least $minLength characters.';
    }
    if (requireUppercase && !_uppercaseRegex.hasMatch(raw)) {
      return 'Password must include at least one uppercase letter.';
    }
    if (requireLowercase && !_lowercaseRegex.hasMatch(raw)) {
      return 'Password must include at least one lowercase letter.';
    }
    if (requireDigit && !_digitRegex.hasMatch(raw)) {
      return 'Password must include at least one number.';
    }
    if (requireSpecialChar && !_specialCharRegex.hasMatch(raw)) {
      return 'Password must include at least one special character.';
    }
    return null;
  }

  /// Validates an HTTP/HTTPS URL.
  static String? url(
    String? value, {
    bool isRequired = true,
    String requiredMessage = 'URL is required.',
    String invalidMessage = 'Enter a valid URL (http/https).',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return isRequired ? requiredMessage : null;
    }

    final uri = Uri.tryParse(trimmed);
    final isValidScheme =
        uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
    if (!isValidScheme || uri.host.isEmpty || !uri.host.contains('.')) {
      return invalidMessage;
    }
    return null;
  }

  /// Creates a validator enforcing a minimum trimmed length.
  static StringValidator minLength(int min, {String? message}) {
    return (value) {
      final trimmed = value?.trim() ?? '';
      if (trimmed.length < min) {
        return message ?? 'Must be at least $min characters.';
      }
      return null;
    };
  }

  /// Creates a validator enforcing a maximum trimmed length.
  static StringValidator maxLength(int max, {String? message}) {
    return (value) {
      final trimmed = value?.trim() ?? '';
      if (trimmed.length > max) {
        return message ?? 'Must be at most $max characters.';
      }
      return null;
    };
  }

  /// Combines multiple validators and returns the first error encountered.
  static StringValidator combine(List<StringValidator> validators) {
    return (value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }
}
