// idiomas do aplicativo: código, país da bandeira e nome no próprio idioma
class AppLanguage {
  const AppLanguage(this.code, this.country, this.name);

  final String code;
  final String country;
  final String name;
}

const appLanguages = <AppLanguage>[
  AppLanguage('ar', 'SA', 'العربية'),
  AppLanguage('bn', 'BD', 'বাংলা'),
  AppLanguage('zh', 'CN', '中文'),
  AppLanguage('de', 'DE', 'Deutsch'),
  AppLanguage('en', 'US', 'English'),
  AppLanguage('fil', 'PH', 'Filipino'),
  AppLanguage('fr', 'FR', 'Français'),
  AppLanguage('hi', 'IN', 'हिन्दी'),
  AppLanguage('id', 'ID', 'Bahasa Indonesia'),
  AppLanguage('it', 'IT', 'Italiano'),
  AppLanguage('jv', 'ID', 'Basa Jawa'),
  AppLanguage('ja', 'JP', '日本語'),
  AppLanguage('ko', 'KR', '한국어'),
  AppLanguage('ml', 'IN', 'മലയാളം'),
  AppLanguage('pnb', 'PK', 'پنجابی'),
  AppLanguage('pl', 'PL', 'Polski'),
  AppLanguage('pt', 'BR', 'Português'),
  AppLanguage('ru', 'RU', 'Русский'),
  AppLanguage('es', 'ES', 'Español'),
  AppLanguage('ta', 'IN', 'தமிழ்'),
  AppLanguage('tr', 'TR', 'Türkçe'),
  AppLanguage('ur', 'PK', 'اردو'),
  AppLanguage('vi', 'VN', 'Tiếng Việt'),
];

const fallbackLanguageCode = 'en';
