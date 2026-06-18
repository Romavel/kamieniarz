// ─── Sub-models ──────────────────────────────────────────────────────────────

enum WizardLevel { okl, cok, plyta, paski }

class WizardElement {
  String name;
  double w; // mm
  double h; // mm
  double th; // cm thickness
  int qty;
  String matRef; // 'main', 'pom1', 'pom2'

  WizardElement({
    required this.name,
    required this.w,
    required this.h,
    required this.th,
    required this.qty,
    this.matRef = 'main',
  });

  WizardElement copyWith({
    String? name,
    double? w,
    double? h,
    double? th,
    int? qty,
    String? matRef,
  }) =>
      WizardElement(
        name: name ?? this.name,
        w: w ?? this.w,
        h: h ?? this.h,
        th: th ?? this.th,
        qty: qty ?? this.qty,
        matRef: matRef ?? this.matRef,
      );
}

class WizardLevelGroup {
  String label;
  double th; // default thickness for the level
  String matRef;
  List<WizardElement> elements;

  WizardLevelGroup({
    required this.label,
    required this.th,
    this.matRef = 'main',
    required this.elements,
  });

  WizardLevelGroup copyWith({
    String? label,
    double? th,
    String? matRef,
    List<WizardElement>? elements,
  }) =>
      WizardLevelGroup(
        label: label ?? this.label,
        th: th ?? this.th,
        matRef: matRef ?? this.matRef,
        elements: elements ?? this.elements.map((e) => e.copyWith()).toList(),
      );
}

class WizardOpaska {
  String kind; // 'wykladziny' | 'kostka_granit' | 'kostka_betonowa' | 'posypka'
  double right; // cm
  double left;
  double front;
  double back;
  String matRef;
  double kostkaRate; // PLN/m2 (only used when kind != wykladziny)

  WizardOpaska({
    required this.kind,
    required this.right,
    required this.left,
    required this.front,
    required this.back,
    required this.matRef,
    required this.kostkaRate,
  });

  WizardOpaska copyWith({
    String? kind,
    double? right,
    double? left,
    double? front,
    double? back,
    String? matRef,
    double? kostkaRate,
  }) =>
      WizardOpaska(
        kind: kind ?? this.kind,
        right: right ?? this.right,
        left: left ?? this.left,
        front: front ?? this.front,
        back: back ?? this.back,
        matRef: matRef ?? this.matRef,
        kostkaRate: kostkaRate ?? this.kostkaRate,
      );
}

class WizardTablicaElement {
  double w; // cm
  double h; // cm
  String shape; // 'rect', 'serce', 'ksiega'
  String label;
  String matRef;

  WizardTablicaElement({
    required this.w,
    required this.h,
    this.shape = 'rect',
    required this.label,
    this.matRef = 'main',
  });

  WizardTablicaElement copyWith({
    double? w,
    double? h,
    String? shape,
    String? label,
    String? matRef,
  }) =>
      WizardTablicaElement(
        w: w ?? this.w,
        h: h ?? this.h,
        shape: shape ?? this.shape,
        label: label ?? this.label,
        matRef: matRef ?? this.matRef,
      );
}

class WizardTablica {
  String schemat; // 'slupek-sciana' | 'tablica' | 'serce' | 'ksiega'
  String litery; // 'piaskowane' | 'kute' | 'wklejane'
  int liczbaLiter;
  List<WizardTablicaElement> elements;

  WizardTablica({
    required this.schemat,
    required this.litery,
    required this.liczbaLiter,
    List<WizardTablicaElement>? elements,
  }) : elements = elements ?? WizardState.presetTablicaElements(schemat);

  WizardTablica copyWith({
    String? schemat,
    String? litery,
    int? liczbaLiter,
    List<WizardTablicaElement>? elements,
  }) =>
      WizardTablica(
        schemat: schemat ?? this.schemat,
        litery: litery ?? this.litery,
        liczbaLiter: liczbaLiter ?? this.liczbaLiter,
        elements: elements ??
            this.elements.map((e) => e.copyWith()).toList(),
      );
}

class WizardMontaz {
  bool fundamentOn;
  double fundamentRate; // PLN/m3
  bool cmentarzOn;
  double cmentarzKwota;
  double transportKm;
  double transportRate; // PLN/km/side

  WizardMontaz({
    required this.fundamentOn,
    required this.fundamentRate,
    required this.cmentarzOn,
    required this.cmentarzKwota,
    required this.transportKm,
    required this.transportRate,
  });

  WizardMontaz copyWith({
    bool? fundamentOn,
    double? fundamentRate,
    bool? cmentarzOn,
    double? cmentarzKwota,
    double? transportKm,
    double? transportRate,
  }) =>
      WizardMontaz(
        fundamentOn: fundamentOn ?? this.fundamentOn,
        fundamentRate: fundamentRate ?? this.fundamentRate,
        cmentarzOn: cmentarzOn ?? this.cmentarzOn,
        cmentarzKwota: cmentarzKwota ?? this.cmentarzKwota,
        transportKm: transportKm ?? this.transportKm,
        transportRate: transportRate ?? this.transportRate,
      );
}

class WizardClient {
  String firstName;
  String lastName;
  String phone;
  String email;
  String notes;

  WizardClient({
    this.firstName = '',
    this.lastName = '',
    this.phone = '',
    this.email = '',
    this.notes = '',
  });

  WizardClient copyWith({
    String? firstName,
    String? lastName,
    String? phone,
    String? email,
    String? notes,
  }) =>
      WizardClient(
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        notes: notes ?? this.notes,
      );
}

// ─── Main state ──────────────────────────────────────────────────────────────

class WizardState {
  String mainMaterial;
  List<String> auxMaterials;
  String type; // 'pojedynczy' | 'podwojny' | 'urnowy' | 'dzieciecy'
  String variant; // 'standard' | 'pasek'
  double grobLen; // cm
  double grobWid; // cm
  List<WizardLevelGroup> levels;
  WizardOpaska opaska;
  WizardTablica tablica;
  WizardMontaz montaz;
  double markup; // percent
  WizardClient client;
  int currentStep;

  WizardState({
    required this.mainMaterial,
    required this.auxMaterials,
    required this.type,
    required this.variant,
    required this.grobLen,
    required this.grobWid,
    required this.levels,
    required this.opaska,
    required this.tablica,
    required this.montaz,
    required this.markup,
    required this.client,
    this.currentStep = 0,
  });

  factory WizardState.initial() => WizardState(
        mainMaterial: 'Bengal Black',
        auxMaterials: ['Granit Strzegom'],
        type: 'pojedynczy',
        variant: 'standard',
        grobLen: 240.0,
        grobWid: 110.0,
        levels: presetLevels('pojedynczy', 'standard'),
        opaska: WizardOpaska(
          kind: 'wykladziny',
          right: 20,
          left: 20,
          front: 40,
          back: 15,
          matRef: 'main',
          kostkaRate: 350,
        ),
        tablica: WizardTablica(
          schemat: 'slupek-sciana',
          litery: 'piaskowane',
          liczbaLiter: 60,
          elements: presetTablicaElements('slupek-sciana'),
        ),
        montaz: WizardMontaz(
          fundamentOn: true,
          fundamentRate: 450,
          cmentarzOn: false,
          cmentarzKwota: 800,
          transportKm: 25,
          transportRate: 4,
        ),
        markup: 15.0,
        client: WizardClient(),
        currentStep: 0,
      );

  WizardState copyWith({
    String? mainMaterial,
    List<String>? auxMaterials,
    String? type,
    String? variant,
    double? grobLen,
    double? grobWid,
    List<WizardLevelGroup>? levels,
    WizardOpaska? opaska,
    WizardTablica? tablica,
    WizardMontaz? montaz,
    double? markup,
    WizardClient? client,
    int? currentStep,
  }) =>
      WizardState(
        mainMaterial: mainMaterial ?? this.mainMaterial,
        auxMaterials: auxMaterials ?? List.of(this.auxMaterials),
        type: type ?? this.type,
        variant: variant ?? this.variant,
        grobLen: grobLen ?? this.grobLen,
        grobWid: grobWid ?? this.grobWid,
        levels: levels ?? _copyLevels(this.levels),
        opaska: opaska ?? this.opaska.copyWith(),
        tablica: tablica ?? this.tablica.copyWith(),
        montaz: montaz ?? this.montaz.copyWith(),
        markup: markup ?? this.markup,
        client: client ?? this.client.copyWith(),
        currentStep: currentStep ?? this.currentStep,
      );

  static List<WizardLevelGroup> _copyLevels(List<WizardLevelGroup> src) =>
      src
          .map((lg) => WizardLevelGroup(
                label: lg.label,
                th: lg.th,
                matRef: lg.matRef,
                elements: lg.elements.map((e) => e.copyWith()).toList(),
              ))
          .toList();

  // ─── Presets ───────────────────────────────────────────────────────────────

  static List<WizardLevelGroup> presetLevels(String type, String variant) {
    switch (type) {
      case 'podwojny':
        return [
          WizardLevelGroup(
            label: 'Okładziny',
            th: 1,
            elements: [
              WizardElement(name: 'Przednia', w: 200, h: 31, th: 1, qty: 1),
              WizardElement(name: 'Podłużna', w: 219, h: 15, th: 2, qty: 2),
              WizardElement(name: 'Wstawka', w: 170, h: 31, th: 1, qty: 1),
            ],
          ),
          WizardLevelGroup(
            label: 'Cokoły',
            th: 2,
            elements: [
              WizardElement(name: 'Podłużny', w: 193, h: 25, th: 2, qty: 2),
              WizardElement(name: 'Poprzeczny', w: 178, h: 25, th: 2, qty: 2),
            ],
          ),
          WizardLevelGroup(
            label: 'Płyta',
            th: 1,
            elements: [
              WizardElement(name: 'Płyta', w: 211, h: 185, th: 1, qty: 1),
            ],
          ),
        ];

      case 'urnowy':
        return [
          WizardLevelGroup(
            label: 'Okładziny',
            th: 1,
            elements: [
              WizardElement(name: 'Przednia', w: 80, h: 25, th: 1, qty: 1),
              WizardElement(name: 'Podłużna', w: 90, h: 15, th: 2, qty: 2),
            ],
          ),
          WizardLevelGroup(
            label: 'Płyta',
            th: 1,
            elements: [
              WizardElement(name: 'Płyta', w: 90, h: 80, th: 1, qty: 1),
            ],
          ),
        ];

      case 'dzieciecy':
        return [
          WizardLevelGroup(
            label: 'Okładziny',
            th: 1,
            elements: [
              WizardElement(name: 'Przednia', w: 70, h: 25, th: 1, qty: 1),
              WizardElement(name: 'Podłużna', w: 130, h: 12, th: 2, qty: 2),
            ],
          ),
          WizardLevelGroup(
            label: 'Płyta',
            th: 1,
            elements: [
              WizardElement(name: 'Płyta', w: 121, h: 65, th: 1, qty: 1),
            ],
          ),
        ];

      case 'pojedynczy':
      default:
        final base = [
          WizardLevelGroup(
            label: 'Okładziny',
            th: 1,
            elements: [
              WizardElement(name: 'Przednia', w: 120, h: 31, th: 1, qty: 1),
              WizardElement(name: 'Podłużna', w: 219, h: 15, th: 2, qty: 2),
              WizardElement(name: 'Wstawka', w: 90, h: 31, th: 1, qty: 1),
            ],
          ),
          WizardLevelGroup(
            label: 'Cokoły',
            th: 2,
            elements: [
              WizardElement(name: 'Podłużny', w: 193, h: 25, th: 2, qty: 2),
              WizardElement(name: 'Poprzeczny', w: 98, h: 25, th: 2, qty: 2),
            ],
          ),
          WizardLevelGroup(
            label: 'Płyta',
            th: 1,
            elements: [
              WizardElement(name: 'Płyta', w: 211, h: 105, th: 1, qty: 1),
            ],
          ),
        ];

        if (variant == 'pasek') {
          // Insert Paski between Cokoły (index 1) and Płyta (index 2)
          base.insert(
            2,
            WizardLevelGroup(
              label: 'Paski',
              th: 2,
              matRef: 'pom1',
              elements: [
                WizardElement(
                    name: 'Poprzeczny', w: 100, h: 5, th: 2, qty: 2,
                    matRef: 'pom1'),
                WizardElement(
                    name: 'Podłużny', w: 195, h: 5, th: 2, qty: 2,
                    matRef: 'pom1'),
              ],
            ),
          );
        }

        return base;
    }
  }

  static List<WizardTablicaElement> presetTablicaElements(String schemat) {
    switch (schemat) {
      case 'tablica':
        return [
          WizardTablicaElement(
              label: 'Tablica', w: 50, h: 70, shape: 'rect', matRef: 'main'),
        ];
      case 'serce':
        return [
          WizardTablicaElement(
              label: 'Tablica (serce)',
              w: 60,
              h: 60,
              shape: 'serce',
              matRef: 'main'),
        ];
      case 'ksiega':
        return [
          WizardTablicaElement(
              label: 'Tablica (księga)',
              w: 90,
              h: 50,
              shape: 'ksiega',
              matRef: 'main'),
        ];
      case 'slupek-sciana':
      default:
        return [
          WizardTablicaElement(
              label: 'Tablica', w: 95, h: 65, shape: 'rect', matRef: 'main'),
          WizardTablicaElement(
              label: 'Słupek', w: 30, h: 110, shape: 'rect', matRef: 'main'),
        ];
    }
  }
}
