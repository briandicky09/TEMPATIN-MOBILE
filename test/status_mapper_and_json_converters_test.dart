import 'package:flutter_test/flutter_test.dart';
import 'package:tempatin_mobile/core/utils/json_converters.dart';
import 'package:tempatin_mobile/core/utils/status_mapper.dart';
import 'package:tempatin_mobile/core/widgets/status_badge.dart';

void main() {
  group('StatusMapper', () {
    test('maps booking statuses case-insensitively with neutral fallback', () {
      expect(StatusMapper.booking('pending'), ('Menunggu Persetujuan', StatusTone.warning));
      expect(StatusMapper.booking('CONFIRMED'), ('Dikonfirmasi (Lunas)', StatusTone.success));
      expect(StatusMapper.booking('rejected'), ('Ditolak', StatusTone.danger));
      expect(StatusMapper.booking('custom_state'), ('custom_state', StatusTone.neutral));
    });

    test('maps invoice, survey, maintenance, and room statuses', () {
      expect(StatusMapper.invoice('paid'), ('Lunas', StatusTone.success));
      expect(StatusMapper.invoice('expired'), ('Kedaluwarsa', StatusTone.danger));
      expect(StatusMapper.survey('approved'), ('Disetujui', StatusTone.info));
      expect(StatusMapper.maintenance('in_progress'), ('Sedang Diproses', StatusTone.info));
      expect(StatusMapper.room('available'), ('Tersedia', StatusTone.success));
      expect(StatusMapper.room('occupied'), ('Terisi', StatusTone.danger));
    });
  });

  group('JSON numeric converters', () {
    test('parses numbers, numeric strings, nulls, and invalid values safely', () {
      expect(doubleFromJson(12), 12.0);
      expect(doubleFromJson('125000.50'), 125000.5);
      expect(doubleFromJson('bad'), 0.0);
      expect(doubleFromJson(null), 0.0);

      expect(nullableDoubleFromJson(null), isNull);
      expect(nullableDoubleFromJson('42.5'), 42.5);
      expect(nullableDoubleFromJson('bad'), isNull);

      expect(intFromJson(15.9), 15);
      expect(intFromJson('42'), 42);
      expect(intFromJson('bad'), 0);
      expect(intFromJson(null), 0);
    });
  });
}
