import 'package:flutter/material.dart';

class ThicknessPrice {
  final String cm;
  final int pricePerM2;

  const ThicknessPrice({required this.cm, required this.pricePerM2});

  factory ThicknessPrice.fromMap(Map<String, dynamic> m) => ThicknessPrice(
        cm: m['cm'] as String,
        pricePerM2: (m['price'] as num).toInt(),
      );

  Map<String, dynamic> toMap() => {'cm': cm, 'price': pricePerM2};
}

class StoneMaterial {
  final String id;
  final String name;
  final String code;
  final String category; // Granit, Marmur, Konglomerat, Piaskowiec
  final String country;
  final Color swatchColor;
  final List<ThicknessPrice> thicknesses;

  const StoneMaterial({
    required this.id,
    required this.name,
    required this.code,
    required this.category,
    required this.country,
    required this.swatchColor,
    required this.thicknesses,
  });

  factory StoneMaterial.fromMap(String id, Map<String, dynamic> m) {
    final swatchHex = m['swatchColor'] as String? ?? 'FF808080';
    final colorValue = int.tryParse(swatchHex, radix: 16) ?? 0xFF808080;
    return StoneMaterial(
      id: id,
      name: m['name'] as String? ?? '',
      code: m['code'] as String? ?? '',
      category: m['category'] as String? ?? '',
      country: m['country'] as String? ?? '',
      swatchColor: Color(colorValue),
      thicknesses: ((m['thicknesses'] as List?) ?? [])
          .map((t) => ThicknessPrice.fromMap(t as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'code': code,
        'category': category,
        'country': country,
        'swatchColor': swatchColor.value.toRadixString(16).toUpperCase(),
        'thicknesses': thicknesses.map((t) => t.toMap()).toList(),
      };

  /// Returns the price per m2 for the nearest available thickness (in cm).
  int priceForThickness(double targetCm) {
    if (thicknesses.isEmpty) return 0;
    ThicknessPrice best = thicknesses.first;
    double bestDiff = double.infinity;
    for (final t in thicknesses) {
      final tcm = double.tryParse(t.cm) ?? 0;
      final diff = (tcm - targetCm).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        best = t;
      }
    }
    return best.pricePerM2;
  }

  static List<StoneMaterial> get samples => const [
        StoneMaterial(
          id: 'gra-001',
          name: 'Bengal Black',
          code: 'GRA-001',
          category: 'Granit',
          country: 'Indie',
          swatchColor: Color(0xFF2B2B2E),
          thicknesses: [
            ThicknessPrice(cm: '3', pricePerM2: 420),
            ThicknessPrice(cm: '4', pricePerM2: 520),
            ThicknessPrice(cm: '5', pricePerM2: 640),
          ],
        ),
        StoneMaterial(
          id: 'gra-002',
          name: 'Bohus Red',
          code: 'GRA-002',
          category: 'Granit',
          country: 'Szwecja',
          swatchColor: Color(0xFF7C4A40),
          thicknesses: [
            ThicknessPrice(cm: '3', pricePerM2: 480),
            ThicknessPrice(cm: '4', pricePerM2: 590),
          ],
        ),
        StoneMaterial(
          id: 'gra-003',
          name: 'Steel Grey',
          code: 'GRA-003',
          category: 'Granit',
          country: 'Indie',
          swatchColor: Color(0xFF6E6E72),
          thicknesses: [
            ThicknessPrice(cm: '2', pricePerM2: 360),
            ThicknessPrice(cm: '3', pricePerM2: 440),
          ],
        ),
        StoneMaterial(
          id: 'gra-004',
          name: 'Impala',
          code: 'GRA-004',
          category: 'Granit',
          country: 'RPA',
          swatchColor: Color(0xFF5A5A60),
          thicknesses: [
            ThicknessPrice(cm: '3', pricePerM2: 400),
            ThicknessPrice(cm: '4', pricePerM2: 500),
          ],
        ),
        StoneMaterial(
          id: 'mar-001',
          name: 'Biała Marianna',
          code: 'MAR-001',
          category: 'Marmur',
          country: 'Polska',
          swatchColor: Color(0xFFE4E0D6),
          thicknesses: [
            ThicknessPrice(cm: '2', pricePerM2: 520),
            ThicknessPrice(cm: '3', pricePerM2: 640),
          ],
        ),
        StoneMaterial(
          id: 'kon-001',
          name: 'Konglomarmur',
          code: 'KON-001',
          category: 'Konglomerat',
          country: 'Włochy',
          swatchColor: Color(0xFFC9BBA6),
          thicknesses: [
            ThicknessPrice(cm: '2', pricePerM2: 380),
            ThicknessPrice(cm: '3', pricePerM2: 460),
          ],
        ),
        StoneMaterial(
          id: 'gra-005',
          name: 'Granit Strzegom',
          code: 'GRA-005',
          category: 'Granit',
          country: 'Polska',
          swatchColor: Color(0xFF9A9A93),
          thicknesses: [
            ThicknessPrice(cm: '3', pricePerM2: 380),
            ThicknessPrice(cm: '4', pricePerM2: 460),
          ],
        ),
      ];
}
