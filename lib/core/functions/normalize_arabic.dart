/// Normalizes Arabic text for forgiving search matching:
/// - Strips Arabic diacritics (tashkeel)
/// - Unifies hamza forms (`أ`, `إ`, `آ` -> `ا`)
/// - Unifies taa marbuta (`ة` -> `ه`) and alif maqsura (`ى` -> `ي`)
String normalizeArabic(String input) {
  return input
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '')
      .replaceAll(RegExp(r'[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي');
}
