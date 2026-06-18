class MonumentElement {
  final String elementName;
  final String material;

  const MonumentElement({
    required this.elementName,
    required this.material,
  });

  factory MonumentElement.fromMap(Map<String, dynamic> m) => MonumentElement(
        elementName: m['elementName'] as String? ?? '',
        material: m['material'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'elementName': elementName,
        'material': material,
      };
}

class Monument {
  final String exhibitId;
  final String name;
  final String type;
  final String mainMaterial;
  final int priceNew;
  final int priceExpo;
  final List<MonumentElement> elements;
  final String? imageUrl;

  const Monument({
    required this.exhibitId,
    required this.name,
    required this.type,
    required this.mainMaterial,
    required this.priceNew,
    required this.priceExpo,
    required this.elements,
    this.imageUrl,
  });

  factory Monument.fromMap(String id, Map<String, dynamic> m) {
    return Monument(
      exhibitId: id,
      name: m['name'] as String? ?? '',
      type: m['type'] as String? ?? '',
      mainMaterial: m['mainMaterial'] as String? ?? '',
      priceNew: (m['priceNew'] as num?)?.toInt() ?? 0,
      priceExpo: (m['priceExpo'] as num?)?.toInt() ?? 0,
      elements: ((m['elements'] as List?) ?? [])
          .map((e) => MonumentElement.fromMap(e as Map<String, dynamic>))
          .toList(),
      imageUrl: m['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'type': type,
        'mainMaterial': mainMaterial,
        'priceNew': priceNew,
        'priceExpo': priceExpo,
        'elements': elements.map((e) => e.toMap()).toList(),
        if (imageUrl != null) 'imageUrl': imageUrl,
      };

  static List<Monument> get samples => const [
        Monument(
          exhibitId: 'WYS-014',
          name: 'Klasyk pojedynczy',
          type: 'Pojedynczy',
          mainMaterial: 'Bengal Black',
          priceNew: 9800,
          priceExpo: 7200,
          elements: [
            MonumentElement(elementName: 'Płyta', material: 'Bengal Black'),
            MonumentElement(elementName: 'Cokoły', material: 'Bengal Black'),
            MonumentElement(elementName: 'Okładziny', material: 'Bengal Black'),
            MonumentElement(elementName: 'Tablica', material: 'Bengal Black'),
          ],
        ),
        Monument(
          exhibitId: 'WYS-013',
          name: 'Podwójny Bohus',
          type: 'Podwójny',
          mainMaterial: 'Bohus Red',
          priceNew: 16400,
          priceExpo: 12900,
          elements: [
            MonumentElement(elementName: 'Płyta', material: 'Bohus Red'),
            MonumentElement(elementName: 'Cokoły', material: 'Bohus Red'),
            MonumentElement(elementName: 'Tablica', material: 'Bohus Red'),
          ],
        ),
        Monument(
          exhibitId: 'WYS-011',
          name: 'Słupek–ściana',
          type: 'Pojedynczy',
          mainMaterial: 'Steel Grey',
          priceNew: 11300,
          priceExpo: 8500,
          elements: [
            MonumentElement(elementName: 'Tablica', material: 'Bengal Black'),
            MonumentElement(elementName: 'Słupek', material: 'Steel Grey'),
            MonumentElement(elementName: 'Cokoły', material: 'Steel Grey'),
          ],
        ),
        Monument(
          exhibitId: 'WYS-009',
          name: 'Urnowy Impala',
          type: 'Urnowy',
          mainMaterial: 'Impala',
          priceNew: 5600,
          priceExpo: 3900,
          elements: [
            MonumentElement(elementName: 'Płyta', material: 'Impala'),
            MonumentElement(elementName: 'Tablica', material: 'Impala'),
          ],
        ),
        Monument(
          exhibitId: 'WYS-005',
          name: 'Aniołek dziecięcy',
          type: 'Dziecięcy',
          mainMaterial: 'Biała Marianna',
          priceNew: 4200,
          priceExpo: 2800,
          elements: [
            MonumentElement(elementName: 'Płyta', material: 'Biała Marianna'),
            MonumentElement(elementName: 'Tablica', material: 'Biała Marianna'),
          ],
        ),
      ];
}
