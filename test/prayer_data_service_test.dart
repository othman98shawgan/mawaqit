import 'package:alfajr/data/prayer_times.dart';
import 'package:alfajr/models/custom_prayer_place.dart';
import 'package:alfajr/services/prayer_csv_service.dart';
import 'package:alfajr/services/prayer_data_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('PrayerDataNotifier', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('persists, updates, and deletes custom places', () async {
      final parsed = PrayerCsvService.parseCsv(PrayerCsvService.generateTemplateCsv());
      final place = CustomPrayerPlace(
        id: 'custom_123',
        name: 'Amman',
        includesDst: true,
        prayers: parsed.prayers,
      );

      final notifier = PrayerDataNotifier();
      await notifier.addPlace(place);

      expect(notifier.places.length, 1);
      expect(notifier.isCustomCity('custom_123'), isTrue);
      expect(notifier.shouldApplyDstForCity('custom_123'), isFalse);
      expect(notifier.shouldApplyDstForCity('alQuds'), isTrue);

      final prefs = await SharedPreferences.getInstance();
      final reloaded = PrayerDataNotifier()..loadFromPrefs(prefs);
      expect(reloaded.places.length, 1);
      expect(reloaded.places.first.name, 'Amman');
      expect(reloaded.places.first.includesDst, isTrue);

      await reloaded.updatePlace(place.copyWith(name: 'Amman Winter', includesDst: false));
      expect(reloaded.shouldApplyDstForCity('custom_123'), isTrue);
      expect(reloaded.getPlaceById('custom_123')?.name, 'Amman Winter');

      await reloaded.deletePlace('custom_123');
      expect(reloaded.places, isEmpty);
      expect(reloaded.getPrayerListForCity('custom_123'), equals(cachedPrayersList));
    });
  });
}
