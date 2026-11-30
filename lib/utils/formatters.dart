String formatCents(int cents) => (cents / 100).toStringAsFixed(2).replaceAll('.', ',');

String formatMoney(int cents) => 'R\$ ${formatCents(cents)}';

String formatQuantity(double value) =>
    value.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '').replaceAll('.', ',');

String formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

String formatDateTime(DateTime date) =>
    '${formatDate(date)} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

double? parseDecimal(String text) => double.tryParse(text.trim().replaceAll(',', '.'));

int? parseCents(String text) {
  final value = parseDecimal(text);
  return value == null ? null : (value * 100).round();
}
