import 'package:flutter_test/flutter_test.dart';
import 'package:hifz_companion/features/salah/domain/salah_settings.dart';

void main() {
  test('SalahSettings defaults to Addis Ababa with Muslim World League', () {
    const settings = SalahSettings();
    expect(settings.locationKey, 'addis_ababa');
    expect(settings.locationName, 'Addis Ababa, Ethiopia');
    expect(settings.calculationMethod, 'muslim_world_league');
    expect(settings.latitude, closeTo(9.032, 0.01));
    expect(settings.longitude, closeTo(38.747, 0.01));

    final times = settings.prayerTimesForDate(DateTime(2026, 12, 11));
    expect(times.keys, containsAll(['fajr', 'dhuhr', 'asr', 'maghrib', 'isha']));
    expect(times['fajr']!.isBefore(times['dhuhr']!), isTrue);
    expect(times['dhuhr']!.isBefore(times['asr']!), isTrue);
    expect(times['asr']!.isBefore(times['maghrib']!), isTrue);
    expect(times['maghrib']!.isBefore(times['isha']!), isTrue);
  });

  test('buildSalahReminderMessage formats full surah and ayah range reminders', () {
    final full = buildSalahReminderMessage(
      prayerLabel: 'Dhuhr',
      surahName: 'Al-Ikhlas',
      startAyah: 1,
      endAyah: 4,
      totalSurahAyahs: 4,
    );
    expect(full, 'Remember to revise Surah Al-Ikhlas on your Dhuhr prayer.');

    final partial = buildSalahReminderMessage(
      prayerLabel: 'Asr',
      surahName: 'Al-Mulk',
      startAyah: 1,
      endAyah: 10,
      totalSurahAyahs: 30,
    );
    expect(
      partial,
      'Remember to revise Surah Al-Mulk (Ayahs 1–10) on your Asr prayer.',
    );
  });
}
