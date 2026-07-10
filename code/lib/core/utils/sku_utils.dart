class SkuUtils {
  /// Generates a 2-character prefix from a name.
  /// Example: "Cà phê sữa" -> "CP", "Sữa" -> "SU", "A" -> "AX"
  static String getPrefix(String name, {String defaultPrefix = 'SP'}) {
    if (name.isEmpty) return defaultPrefix;

    // Remove Vietnamese accents to get clean initials
    final cleanName = removeVietnameseAccents(name.toLowerCase());

    final words = cleanName.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return defaultPrefix;

    if (words.length == 1) {
      final word = words[0];
      if (word.length >= 2) {
        return word.substring(0, 2).toUpperCase();
      } else {
        return word.toUpperCase().padRight(2, 'X');
      }
    } else {
      final first = words[0][0];
      final second = words[1][0];
      return (first + second).toUpperCase();
    }
  }

  /// Helper to remove Vietnamese accents and special characters
  static String removeVietnameseAccents(String input) {
    return input
        .replaceAll(RegExp(r'[àáạảãâầấậẩẫăằắặẳẵ]'), 'a')
        .replaceAll(RegExp(r'[èéẹẻẽêềếệểễ]'), 'e')
        .replaceAll(RegExp(r'[ìíịỉĩ]'), 'i')
        .replaceAll(RegExp(r'[òóọỏõôồốộổỗơờớợởỡ]'), 'o')
        .replaceAll(RegExp(r'[ùúụủũưừứựửữ]'), 'u')
        .replaceAll(RegExp(r'[ỳýỵỷỹ]'), 'y')
        .replaceAll(RegExp(r'[đ]'), 'd');
  }

  /// Generates a unique SKU by checking existence via a callback.
  static Future<String> generateUniqueSku({
    required String name,
    required String defaultPrefix,
    required Future<bool> Function(String) isExists,
  }) async {
    final basePrefix = getPrefix(name, defaultPrefix: defaultPrefix);
    int suffix = 1;
    String sku = '$basePrefix${suffix.toString().padLeft(2, '0')}';

    while (await isExists(sku)) {
      suffix++;
      sku = '$basePrefix${suffix.toString().padLeft(2, '0')}';
    }

    return sku;
  }
}
