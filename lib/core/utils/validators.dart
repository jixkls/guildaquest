String? validateRequired(String? value, {String field = 'Campo'}) {
  if (value == null || value.trim().isEmpty) {
    return '$field é obrigatório.';
  }
  return null;
}

String? validatePositiveInt(String? value, {String field = 'Valor'}) {
  if (value == null || value.trim().isEmpty) return '$field é obrigatório.';
  final n = int.tryParse(value.trim());
  if (n == null) return '$field deve ser um número inteiro.';
  if (n <= 0) return '$field deve ser maior que zero.';
  return null;
}

String? validateNonNegativeInt(String? value, {String field = 'Valor'}) {
  if (value == null || value.trim().isEmpty) return '$field é obrigatório.';
  final n = int.tryParse(value.trim());
  if (n == null) return '$field deve ser um número inteiro.';
  if (n < 0) return '$field não pode ser negativo.';
  return null;
}
