class AppSettings {
  final String companyName;
  final String nip;
  final String phone;
  final String email;

  // Pricing rates
  final double letterKuta;
  final double lampion;
  final double kostkaGranit;
  final double kostkaBetonowa;
  final double kostkaPosypka;
  final double transportRate;
  final double fundamentRate;
  final double defaultMarkup;
  final double vat;

  const AppSettings({
    this.companyName = 'Zakład Kamieniarski Mariusz Derkacz',
    this.nip = '712-345-67-89',
    this.phone = '601 234 567',
    this.email = '',
    this.letterKuta = 18.0,
    this.lampion = 180.0,
    this.kostkaGranit = 350.0,
    this.kostkaBetonowa = 130.0,
    this.kostkaPosypka = 190.0,
    this.transportRate = 4.0,
    this.fundamentRate = 450.0,
    this.defaultMarkup = 15.0,
    this.vat = 23.0,
  });

  factory AppSettings.defaults() => const AppSettings();

  factory AppSettings.fromMap(Map<String, dynamic> m) => AppSettings(
        companyName: m['companyName'] as String? ??
            'Zakład Kamieniarski Mariusz Derkacz',
        nip: m['nip'] as String? ?? '712-345-67-89',
        phone: m['phone'] as String? ?? '601 234 567',
        email: m['email'] as String? ?? '',
        letterKuta: (m['letterKuta'] as num?)?.toDouble() ?? 18.0,
        lampion: (m['lampion'] as num?)?.toDouble() ?? 180.0,
        kostkaGranit: (m['kostkaGranit'] as num?)?.toDouble() ?? 350.0,
        kostkaBetonowa: (m['kostkaBetonowa'] as num?)?.toDouble() ?? 130.0,
        kostkaPosypka: (m['kostkaPosypka'] as num?)?.toDouble() ?? 190.0,
        transportRate: (m['transportRate'] as num?)?.toDouble() ?? 4.0,
        fundamentRate: (m['fundamentRate'] as num?)?.toDouble() ?? 450.0,
        defaultMarkup: (m['defaultMarkup'] as num?)?.toDouble() ?? 15.0,
        vat: (m['vat'] as num?)?.toDouble() ?? 23.0,
      );

  Map<String, dynamic> toMap() => {
        'companyName': companyName,
        'nip': nip,
        'phone': phone,
        'email': email,
        'letterKuta': letterKuta,
        'lampion': lampion,
        'kostkaGranit': kostkaGranit,
        'kostkaBetonowa': kostkaBetonowa,
        'kostkaPosypka': kostkaPosypka,
        'transportRate': transportRate,
        'fundamentRate': fundamentRate,
        'defaultMarkup': defaultMarkup,
        'vat': vat,
      };

  AppSettings copyWith({
    String? companyName,
    String? nip,
    String? phone,
    String? email,
    double? letterKuta,
    double? lampion,
    double? kostkaGranit,
    double? kostkaBetonowa,
    double? kostkaPosypka,
    double? transportRate,
    double? fundamentRate,
    double? defaultMarkup,
    double? vat,
  }) =>
      AppSettings(
        companyName: companyName ?? this.companyName,
        nip: nip ?? this.nip,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        letterKuta: letterKuta ?? this.letterKuta,
        lampion: lampion ?? this.lampion,
        kostkaGranit: kostkaGranit ?? this.kostkaGranit,
        kostkaBetonowa: kostkaBetonowa ?? this.kostkaBetonowa,
        kostkaPosypka: kostkaPosypka ?? this.kostkaPosypka,
        transportRate: transportRate ?? this.transportRate,
        fundamentRate: fundamentRate ?? this.fundamentRate,
        defaultMarkup: defaultMarkup ?? this.defaultMarkup,
        vat: vat ?? this.vat,
      );
}
