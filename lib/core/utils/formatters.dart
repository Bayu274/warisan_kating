/// Shared formatting helpers for prices and timestamps.
String formatRupiah(double price, {String listingType = 'Jual'}) {
  if (price <= 0) {
    return listingType == 'Jual' ? 'Barter / Gratis' : listingType;
  }
  final digits = price.toStringAsFixed(0);
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  return 'Rp $buffer';
}

/// Formats [dt] into a concise Indonesian relative time or `dd/mm/yyyy`.
String formatRelativeTime(DateTime dt, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(dt);
  if (diff.inMinutes < 1) return 'Baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes} mnt lalu';
  if (diff.inHours < 24) return '${diff.inHours} jam lalu';
  if (diff.inDays < 7) return '${diff.inDays} hr lalu';
  return '${dt.day}/${dt.month}/${dt.year}';
}
