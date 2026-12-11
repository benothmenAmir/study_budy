/// The fixed palette of 8 subject colors (ARGB), AC2.
abstract final class SubjectPalette {
  static const int red = 0xFFE53935;
  static const int orange = 0xFFFF8A00;
  static const int yellow = 0xFFFFC93C;
  static const int green = 0xFF4CAF50;
  static const int teal = 0xFF26A69A;
  static const int blue = 0xFF42A5F5;
  static const int purple = 0xFF7E57C2;
  static const int pink = 0xFFEC407A;

  static const List<int> colors = [
    red,
    orange,
    yellow,
    green,
    teal,
    blue,
    purple,
    pink,
  ];

  /// Used for stored values that match no known color.
  static const int fallback = orange;

  static bool contains(int colorValue) => colors.contains(colorValue);
}
