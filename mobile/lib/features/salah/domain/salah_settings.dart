import 'package:adhan/adhan.dart';

class SalahLocationOption {
  const SalahLocationOption({
    required this.key,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String key;
  final String name;
  final double latitude;
  final double longitude;
}

class SalahCalculationMethodOption {
  const SalahCalculationMethodOption({
    required this.key,
    required this.label,
    required this.adhanMethod,
  });

  final String key;
  final String label;
  final CalculationMethod adhanMethod;
}

const List<SalahLocationOption> defaultSalahLocations = [
  SalahLocationOption(
    key: 'addis_ababa',
    name: 'Addis Ababa, Ethiopia',
    latitude: 9.0320,
    longitude: 38.7469,
  ),
  SalahLocationOption(
    key: 'dire_dawa',
    name: 'Dire Dawa, Ethiopia',
    latitude: 9.6009,
    longitude: 41.8501,
  ),
  SalahLocationOption(
    key: 'adama',
    name: 'Adama, Ethiopia',
    latitude: 8.5400,
    longitude: 39.2700,
  ),
  SalahLocationOption(
    key: 'harar',
    name: 'Harar, Ethiopia',
    latitude: 9.3139,
    longitude: 42.1182,
  ),
  SalahLocationOption(
    key: 'jimma',
    name: 'Jimma, Ethiopia',
    latitude: 7.6734,
    longitude: 36.8344,
  ),
  SalahLocationOption(
    key: 'hawassa',
    name: 'Hawassa, Ethiopia',
    latitude: 7.0621,
    longitude: 38.4763,
  ),
  SalahLocationOption(
    key: 'bahir_dar',
    name: 'Bahir Dar, Ethiopia',
    latitude: 11.5742,
    longitude: 37.3614,
  ),
  SalahLocationOption(
    key: 'gondar',
    name: 'Gondar, Ethiopia',
    latitude: 12.6030,
    longitude: 37.4521,
  ),
  SalahLocationOption(
    key: 'mekelle',
    name: 'Mekelle, Ethiopia',
    latitude: 13.4967,
    longitude: 39.4753,
  ),
  SalahLocationOption(
    key: 'makkah',
    name: 'Makkah, Saudi Arabia',
    latitude: 21.4225,
    longitude: 39.8262,
  ),
  SalahLocationOption(
    key: 'madinah',
    name: 'Madinah, Saudi Arabia',
    latitude: 24.4672,
    longitude: 39.6112,
  ),
  SalahLocationOption(
    key: 'cairo',
    name: 'Cairo, Egypt',
    latitude: 30.0444,
    longitude: 31.2357,
  ),
  SalahLocationOption(
    key: 'riyadh',
    name: 'Riyadh, Saudi Arabia',
    latitude: 24.7136,
    longitude: 46.6753,
  ),
  SalahLocationOption(
    key: 'istanbul',
    name: 'Istanbul, Turkey',
    latitude: 41.0082,
    longitude: 28.9784,
  ),
  SalahLocationOption(
    key: 'london',
    name: 'London, UK',
    latitude: 51.5072,
    longitude: -0.1276,
  ),
  SalahLocationOption(
    key: 'new_york',
    name: 'New York, USA',
    latitude: 40.7128,
    longitude: -74.0060,
  ),
  SalahLocationOption(
    key: 'toronto',
    name: 'Toronto, Canada',
    latitude: 43.6532,
    longitude: -79.3832,
  ),
  SalahLocationOption(
    key: 'kuala_lumpur',
    name: 'Kuala Lumpur, Malaysia',
    latitude: 3.1390,
    longitude: 101.6869,
  ),
];

const List<SalahCalculationMethodOption> salahCalculationMethods = [
  SalahCalculationMethodOption(
    key: 'muslim_world_league',
    label: 'Muslim World League',
    adhanMethod: CalculationMethod.muslim_world_league,
  ),
  SalahCalculationMethodOption(
    key: 'umm_al_qura',
    label: 'Umm al-Qura (Makkah)',
    adhanMethod: CalculationMethod.umm_al_qura,
  ),
  SalahCalculationMethodOption(
    key: 'egyptian',
    label: 'Egyptian General Authority',
    adhanMethod: CalculationMethod.egyptian,
  ),
  SalahCalculationMethodOption(
    key: 'karachi',
    label: 'University of Islamic Sciences, Karachi',
    adhanMethod: CalculationMethod.karachi,
  ),
  SalahCalculationMethodOption(
    key: 'north_america',
    label: 'ISNA (North America)',
    adhanMethod: CalculationMethod.north_america,
  ),
  SalahCalculationMethodOption(
    key: 'dubai',
    label: 'Dubai',
    adhanMethod: CalculationMethod.dubai,
  ),
  SalahCalculationMethodOption(
    key: 'kuwait',
    label: 'Kuwait',
    adhanMethod: CalculationMethod.kuwait,
  ),
  SalahCalculationMethodOption(
    key: 'qatar',
    label: 'Qatar',
    adhanMethod: CalculationMethod.qatar,
  ),
  SalahCalculationMethodOption(
    key: 'singapore',
    label: 'Singapore',
    adhanMethod: CalculationMethod.singapore,
  ),
  SalahCalculationMethodOption(
    key: 'turkey',
    label: 'Turkey (Diyanet)',
    adhanMethod: CalculationMethod.turkey,
  ),
];

class SalahSettings {
  const SalahSettings({
    this.locationKey = 'addis_ababa',
    this.locationName = 'Addis Ababa, Ethiopia',
    this.latitude = 9.0320,
    this.longitude = 38.7469,
    this.calculationMethod = 'muslim_world_league',
    this.enabledPrayers = const {},
  });

  final String locationKey;
  final String locationName;
  final double latitude;
  final double longitude;
  final String calculationMethod;
  final Set<String> enabledPrayers;

  SalahSettings copyWith({
    String? locationKey,
    String? locationName,
    double? latitude,
    double? longitude,
    String? calculationMethod,
    Set<String>? enabledPrayers,
  }) {
    return SalahSettings(
      locationKey: locationKey ?? this.locationKey,
      locationName: locationName ?? this.locationName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      enabledPrayers: enabledPrayers ?? this.enabledPrayers,
    );
  }

  Map<String, dynamic> toJson() => {
        'location_key': locationKey,
        'location_name': locationName,
        'latitude': latitude,
        'longitude': longitude,
        'calculation_method': calculationMethod,
        'enabled_prayers': enabledPrayers.toList(),
      };

  factory SalahSettings.fromJson(Map<String, dynamic> json) {
    final rawPrayers = (json['enabled_prayers'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toSet() ??
        const <String>{};
    return SalahSettings(
      locationKey: (json['location_key'] as String?) ?? 'addis_ababa',
      locationName:
          (json['location_name'] as String?) ?? 'Addis Ababa, Ethiopia',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 9.0320,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 38.7469,
      calculationMethod:
          (json['calculation_method'] as String?) ?? 'muslim_world_league',
      enabledPrayers: rawPrayers,
    );
  }

  /// Calculates the 5 daily Salah times for [date] using the configured
  /// location and calculation method (Addis Ababa + Muslim World League by default).
  Map<String, DateTime> prayerTimesForDate(DateTime date) {
    final methodOption = salahCalculationMethods.firstWhere(
      (m) => m.key == calculationMethod,
      orElse: () => salahCalculationMethods.first,
    );
    final params = methodOption.adhanMethod.getParameters();
    params.madhab = Madhab.shafi;
    final coordinates = Coordinates(latitude, longitude);
    final components = DateComponents(date.year, date.month, date.day);
    final times = PrayerTimes(coordinates, components, params);

    return {
      'fajr': times.fajr,
      'dhuhr': times.dhuhr,
      'asr': times.asr,
      'maghrib': times.maghrib,
      'isha': times.isha,
    };
  }
}

/// Builds a calm, clear Salah reminder notification message.
String buildSalahReminderMessage({
  required String prayerLabel,
  required String surahName,
  required int startAyah,
  required int endAyah,
  int? totalSurahAyahs,
}) {
  final isFullSurah =
      startAyah == 1 && totalSurahAyahs != null && endAyah >= totalSurahAyahs;
  if (isFullSurah) {
    return 'Remember to revise Surah $surahName on your $prayerLabel prayer.';
  }
  return 'Remember to revise Surah $surahName (Ayahs $startAyah–$endAyah) on your $prayerLabel prayer.';
}
