class ReciterOption {
  const ReciterOption({
    required this.slug,
    required this.name,
    required this.nameArabic,
    required this.baseUrl,
  });

  final String slug;
  final String name;
  final String nameArabic;
  final String baseUrl;

  String audioUrlFor(int surahNumber, int ayahNumber) {
    final sss = surahNumber.toString().padLeft(3, '0');
    final aaa = ayahNumber.toString().padLeft(3, '0');
    return '$baseUrl/$sss$aaa.mp3';
  }
}

const availableReciters = [
  ReciterOption(
    slug: 'alafasy',
    name: 'Mishary Rashid Alafasy',
    nameArabic: 'مشاري راشد العفاسي',
    baseUrl: 'https://everyayah.com/data/Alafasy_128kbps',
  ),
  ReciterOption(
    slug: 'husary',
    name: 'Mahmoud Khalil Al-Husary',
    nameArabic: 'محمود خليل الحصري',
    baseUrl: 'https://everyayah.com/data/Husary_128kbps',
  ),
  ReciterOption(
    slug: 'abdul_basit',
    name: 'AbdulBaset AbdulSamad',
    nameArabic: 'عبد الباسط عبد الصمد',
    baseUrl: 'https://everyayah.com/data/Abdul_Basit_Murattal_192kbps',
  ),
];

ReciterOption reciterBySlug(String slug) {
  return availableReciters.firstWhere(
    (r) => r.slug == slug,
    orElse: () => availableReciters.first,
  );
}
