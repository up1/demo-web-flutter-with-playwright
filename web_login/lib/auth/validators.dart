/// Form validators. Return an error message, or null when valid.
class Validators {
  static const usernameRequired = 'Username is required';
  static const passwordRequired = 'Password is required';
  static const passwordWeak =
      'Password must be at least 8 characters with upper, lower, number and special character';

  static String? username(String? value) {
    if (value == null || value.trim().isEmpty) return usernameRequired;
    return null;
  }

  /// Strong password: >= 8 chars, upper, lower, digit and special character.
  static String? password(String? value) {
    if (value == null || value.isEmpty) return passwordRequired;
    final strong = value.length >= 8 &&
        RegExp(r'[A-Z]').hasMatch(value) &&
        RegExp(r'[a-z]').hasMatch(value) &&
        RegExp(r'[0-9]').hasMatch(value) &&
        RegExp(r'[^A-Za-z0-9]').hasMatch(value);
    return strong ? null : passwordWeak;
  }
}
