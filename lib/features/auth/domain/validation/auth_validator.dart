class AuthValidator {
  const AuthValidator._();

  static const int minNameLength = 2;
  static const int maxNameLength = 40;
  static const int minPasswordLength = 8;

  static final RegExp _emailPattern = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static String normalizeEmail(String value) => value.trim().toLowerCase();

  static String normalizeName(String value) => value.trim();

  static String? validateName(String value) {
    final name = normalizeName(value);
    if (name.length < minNameLength || name.length > maxNameLength) {
      return 'Name must be between 2 and 40 characters';
    }
    return null;
  }

  static String? validateEmail(String value) {
    if (!_emailPattern.hasMatch(normalizeEmail(value))) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? validatePassword(String value) {
    if (value.length < minPasswordLength) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  static String? validateNotEmpty(String value, String fieldName) {
    if (value.trim().isEmpty) return 'Enter your $fieldName';
    return null;
  }

  static String? validateConfirmPassword(String password, String confirm) {
    if (password != confirm) return 'Passwords do not match';
    return null;
  }
}
