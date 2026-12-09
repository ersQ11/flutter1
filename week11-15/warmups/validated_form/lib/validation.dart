String? validateName(String? value) =>
    (value?.trim() ?? '').isEmpty ? 'Enter your name' : null;

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)
      ? null
      : 'Enter a valid email';
}
