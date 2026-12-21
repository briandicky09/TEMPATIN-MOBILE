import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tempatin_mobile/core/utils/currency_formatter.dart';
import 'package:tempatin_mobile/core/utils/date_formatter.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('CurrencyFormatter', () {
    test('formats IDR values without decimal digits', () {
      expect(CurrencyFormatter.formatIdr(0), 'Rp 0');
      expect(CurrencyFormatter.formatIdr(850000), 'Rp 850.000');
      expect(CurrencyFormatter.formatIdr(1250000), 'Rp 1.250.000');
    });

    test('formats monthly rental pricing label', () {
      expect(CurrencyFormatter.formatMonthly(850000), 'Rp 850.000 / bln');
    });
  });

  group('DateFormatter', () {
    final sample = DateTime(2026, 5, 9, 14, 30);

    test('formats shortDate and dateTime in id_ID locale', () {
      expect(DateFormatter.shortDate(sample), '09 Mei 2026');
      expect(DateFormatter.dateTime(sample), '09 Mei 2026, 14:30');
    });

    test('formats apiDate as ISO yyyy-MM-dd', () {
      expect(DateFormatter.apiDate(sample), '2026-05-09');
    });
  });
}
