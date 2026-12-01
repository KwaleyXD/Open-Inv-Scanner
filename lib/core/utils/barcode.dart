/// UPC-A and its zero-prefixed EAN-13 representation identify the same item.
/// Keep the original value first so exact catalog matches take precedence.
List<String> barcodeVariants(String value) {
  final code = value.trim();
  if (RegExp(r'^\d{12}$').hasMatch(code)) return [code, '0$code'];
  if (RegExp(r'^0\d{12}$').hasMatch(code)) return [code, code.substring(1)];
  return [code];
}
