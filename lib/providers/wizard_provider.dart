import 'package:flutter/foundation.dart';
import '../models/wizard_state.dart';

// ─── Calc result types ────────────────────────────────────────────────────────

class LevelCalc {
  final String label;
  final double area; // m2
  final int cost; // PLN

  const LevelCalc({
    required this.label,
    required this.area,
    required this.cost,
  });
}

class WizardCalcResult {
  final double totalArea; // m2 — sum of all level areas
  final int materialCost; // PLN — sum of level costs
  final double oArea; // m2 — opaska area
  final int opaskaCost; // PLN
  final int tablicaCost; // PLN — stone elements
  final int lettersCost; // PLN — kute/piaskowane letters
  final double autoVol; // m3 — fundament volume estimate
  final int fundamentCost; // PLN
  final int cmentarzCost; // PLN
  final int transportCost; // PLN
  final int montazCost; // PLN — fundament + cmentarz + transport
  final int netto; // PLN — material + opaska + tablica + letters + montaz
  final int narzut; // PLN — netto * markup%
  final int total; // PLN — netto + narzut
  final List<LevelCalc> levelCosts;

  const WizardCalcResult({
    required this.totalArea,
    required this.materialCost,
    required this.oArea,
    required this.opaskaCost,
    required this.tablicaCost,
    required this.lettersCost,
    required this.autoVol,
    required this.fundamentCost,
    required this.cmentarzCost,
    required this.transportCost,
    required this.montazCost,
    required this.netto,
    required this.narzut,
    required this.total,
    required this.levelCosts,
  });
}

// ─── Provider ─────────────────────────────────────────────────────────────────

class WizardProvider extends ChangeNotifier {
  WizardState _state = WizardState.initial();

  WizardState get state => _state;

  // Base prices per m2 at reference thickness (3 cm unless noted).
  // Formula: price = base * (0.7 + 0.06 * thicknessCm)
  static const Map<String, int> _matBase = {
    'Bengal Black': 640,
    'Bohus Red': 590,
    'Steel Grey': 540,
    'Impala': 500,
    'Granit Strzegom': 420,
    'Biała Marianna': 640,
    'Paradiso': 560,
    'Konglomarmur': 460,
  };

  // Fallback letter rates (PLN/letter) keyed by litery kind
  static const Map<String, double> _letterRates = {
    'piaskowane': 0.0,
    'kute': 18.0,
    'wklejane': 8.0,
  };

  double pricePerM2(String materialName, double thicknessCm) {
    final base = _matBase[materialName] ?? 500;
    return base * (0.7 + 0.06 * thicknessCm);
  }

  String resolveMat(String ref) {
    switch (ref) {
      case 'pom1':
        return _state.auxMaterials.isNotEmpty
            ? _state.auxMaterials[0]
            : _state.mainMaterial;
      case 'pom2':
        return _state.auxMaterials.length > 1
            ? _state.auxMaterials[1]
            : _state.mainMaterial;
      case 'main':
      default:
        return _state.mainMaterial;
    }
  }

  WizardCalcResult calc() {
    final s = _state;

    // ── 1. Level costs ──────────────────────────────────────────────────────
    final levelCalcs = <LevelCalc>[];
    double totalArea = 0;
    int materialCost = 0;

    for (final level in s.levels) {
      double levelArea = 0;
      int levelCost = 0;

      for (final el in level.elements) {
        // Area in m2: w (mm) * h (mm) * qty / 1_000_000
        final area = el.w * el.h * el.qty / 1000000;
        final matName = resolveMat(el.matRef);
        final price = pricePerM2(matName, el.th);
        levelArea += area;
        levelCost += (area * price).round();
      }

      totalArea += levelArea;
      materialCost += levelCost;
      levelCalcs.add(LevelCalc(
        label: level.label,
        area: levelArea,
        cost: levelCost,
      ));
    }

    // ── 2. Opaska ───────────────────────────────────────────────────────────
    final op = s.opaska;
    double oArea = 0;
    int opaskaCost = 0;

    // Grave perimeter with naddatek (5 cm each side for wykładziny)
    if (op.kind == 'wykladziny') {
      // Use material pricing at 3 cm
      final matName = resolveMat(op.matRef);
      final unitPrice = pricePerM2(matName, 3.0);

      // Perimeter area including naddatek of 5 cm on each outer edge
      // Opaska surrounds the grave: right + left + front + back widths
      // We compute as 4 strips minus the corners (approximate rectangular ring)
      final grobLenM = s.grobLen / 100;
      final grobWidM = s.grobWid / 100;
      final rightM = (op.right + 5) / 100;
      final leftM = (op.left + 5) / 100;
      final frontM = (op.front + 5) / 100;
      final backM = (op.back + 5) / 100;

      final outerLen = grobLenM + leftM + rightM;
      final outerWid = grobWidM + frontM + backM;
      final outerArea = outerLen * outerWid;
      final innerArea = grobLenM * grobWidM;
      oArea = outerArea - innerArea;
      opaskaCost = (oArea * unitPrice).round();
    } else {
      // Kostka / posypka: exact perimeter without naddatek
      final grobLenM = s.grobLen / 100;
      final grobWidM = s.grobWid / 100;
      final rightM = op.right / 100;
      final leftM = op.left / 100;
      final frontM = op.front / 100;
      final backM = op.back / 100;

      final outerLen = grobLenM + leftM + rightM;
      final outerWid = grobWidM + frontM + backM;
      final outerArea = outerLen * outerWid;
      final innerArea = grobLenM * grobWidM;
      oArea = outerArea - innerArea;
      opaskaCost = (oArea * op.kostkaRate).round();
    }

    // ── 3. Tablica ──────────────────────────────────────────────────────────
    int tablicaCost = 0;

    for (final te in s.tablica.elements) {
      // Area in m2: w (cm) * h (cm) / 10000
      final area = te.w * te.h / 10000;
      final matName = resolveMat(te.matRef);
      final price = pricePerM2(matName, 3.0); // standard 3 cm for tablica
      tablicaCost += (area * price).round();
    }

    // ── 4. Letters ──────────────────────────────────────────────────────────
    final letterRate = _letterRates[s.tablica.litery] ?? 0.0;
    final lettersCost = (s.tablica.liczbaLiter * letterRate).round();

    // ── 5. Montaz ───────────────────────────────────────────────────────────
    // Auto fundament volume: opaska area * 0.6 m depth
    final autoVol = oArea * 0.6;

    final fundamentCost = s.montaz.fundamentOn
        ? (autoVol * s.montaz.fundamentRate).round()
        : 0;

    final cmentarzCost =
        s.montaz.cmentarzOn ? s.montaz.cmentarzKwota.round() : 0;

    // Transport: km * rate * 2 (round trip)
    final transportCost =
        (s.montaz.transportKm * s.montaz.transportRate * 2).round();

    final montazCost = fundamentCost + cmentarzCost + transportCost;

    // ── 6. Totals ───────────────────────────────────────────────────────────
    final netto =
        materialCost + opaskaCost + tablicaCost + lettersCost + montazCost;
    final narzut = (netto * s.markup / 100).round();
    final total = netto + narzut;

    return WizardCalcResult(
      totalArea: totalArea,
      materialCost: materialCost,
      oArea: oArea,
      opaskaCost: opaskaCost,
      tablicaCost: tablicaCost,
      lettersCost: lettersCost,
      autoVol: autoVol,
      fundamentCost: fundamentCost,
      cmentarzCost: cmentarzCost,
      transportCost: transportCost,
      montazCost: montazCost,
      netto: netto,
      narzut: narzut,
      total: total,
      levelCosts: levelCalcs,
    );
  }

  // ─── Mutation helpers ──────────────────────────────────────────────────────

  void _update(void Function(WizardState) mut) {
    final s = _state.copyWith();
    mut(s);
    _state = s;
    notifyListeners();
  }

  // ─── Material mutations ────────────────────────────────────────────────────

  void setMainMaterial(String name) {
    _update((s) => s.mainMaterial = name);
  }

  void toggleAuxMaterial(String name) {
    _update((s) {
      if (s.auxMaterials.contains(name)) {
        s.auxMaterials = s.auxMaterials.where((m) => m != name).toList();
      } else {
        s.auxMaterials = [...s.auxMaterials, name];
      }
    });
  }

  // ─── Type / Variant mutations ──────────────────────────────────────────────

  void setType(String type) {
    _update((s) {
      s.type = type;
      if (type != 'pojedynczy') s.variant = 'standard';
      switch (type) {
        case 'podwojny':
          s.grobLen = 240.0;
          s.grobWid = 195.0;
          break;
        case 'urnowy':
          s.grobLen = 110.0;
          s.grobWid = 90.0;
          break;
        case 'dzieciecy':
          s.grobLen = 140.0;
          s.grobWid = 80.0;
          break;
        case 'pojedynczy':
        default:
          s.grobLen = 240.0;
          s.grobWid = 110.0;
      }
      s.levels = WizardState.presetLevels(type, s.variant);
    });
  }

  void setVariant(String variant) {
    _update((s) {
      s.variant = variant;
      s.levels = WizardState.presetLevels(s.type, variant);
    });
  }

  // ─── Dimensions ───────────────────────────────────────────────────────────

  void setGrobLen(double v) {
    _update((s) => s.grobLen = v);
  }

  void setGrobWid(double v) {
    _update((s) => s.grobWid = v);
  }

  // ─── Level mutations ───────────────────────────────────────────────────────

  void setLevelTh(int li, double th) {
    _update((s) {
      if (li < s.levels.length) {
        s.levels[li].th = th;
      }
    });
  }

  void setLevelMat(int li, String ref) {
    _update((s) {
      if (li < s.levels.length) {
        s.levels[li].matRef = ref;
      }
    });
  }

  void updateElement(int li, int ei,
      {String? name, double? w, double? h, double? th, int? qty,
      String? matRef}) {
    _update((s) {
      if (li < s.levels.length && ei < s.levels[li].elements.length) {
        final el = s.levels[li].elements[ei];
        s.levels[li].elements[ei] = el.copyWith(
          name: name,
          w: w,
          h: h,
          th: th,
          qty: qty,
          matRef: matRef,
        );
      }
    });
  }

  void addElement(int li) {
    _update((s) {
      if (li < s.levels.length) {
        s.levels[li].elements.add(WizardElement(
          name: 'Nowy element',
          w: 100,
          h: 10,
          th: s.levels[li].th,
          qty: 1,
          matRef: s.levels[li].matRef,
        ));
      }
    });
  }

  void removeElement(int li, int ei) {
    _update((s) {
      if (li < s.levels.length &&
          ei < s.levels[li].elements.length &&
          s.levels[li].elements.length > 1) {
        s.levels[li].elements.removeAt(ei);
      }
    });
  }

  // ─── Opaska mutations ──────────────────────────────────────────────────────

  void setOpaskaKind(String kind) {
    _update((s) {
      s.opaska = s.opaska.copyWith(kind: kind);
      // Update kostkaRate to match default for the kind
      double rate = s.opaska.kostkaRate;
      switch (kind) {
        case 'kostka_granit':
          rate = 350;
          break;
        case 'kostka_betonowa':
          rate = 130;
          break;
        case 'posypka':
          rate = 190;
          break;
      }
      s.opaska = s.opaska.copyWith(kostkaRate: rate);
    });
  }

  void setOpaskaField(String field, double value) {
    _update((s) {
      switch (field) {
        case 'right':
          s.opaska = s.opaska.copyWith(right: value);
          break;
        case 'left':
          s.opaska = s.opaska.copyWith(left: value);
          break;
        case 'front':
          s.opaska = s.opaska.copyWith(front: value);
          break;
        case 'back':
          s.opaska = s.opaska.copyWith(back: value);
          break;
        case 'kostkaRate':
          s.opaska = s.opaska.copyWith(kostkaRate: value);
          break;
      }
    });
  }

  void setOpaskaMat(String ref) {
    _update((s) {
      s.opaska = s.opaska.copyWith(matRef: ref);
    });
  }

  // ─── Tablica mutations ─────────────────────────────────────────────────────

  void setSchemat(String schemat) {
    _update((s) {
      s.tablica = s.tablica.copyWith(
        schemat: schemat,
        elements: WizardState.presetTablicaElements(schemat),
      );
    });
  }

  void setTablicaElemField(int ei, {double? w, double? h}) {
    _update((s) {
      if (ei < s.tablica.elements.length) {
        s.tablica.elements[ei] = s.tablica.elements[ei].copyWith(w: w, h: h);
      }
    });
  }

  void setTablicaElemMat(int ei, String ref) {
    _update((s) {
      if (ei < s.tablica.elements.length) {
        s.tablica.elements[ei] =
            s.tablica.elements[ei].copyWith(matRef: ref);
      }
    });
  }

  void setLitery(String v) {
    _update((s) => s.tablica = s.tablica.copyWith(litery: v));
  }

  void setLiczbaLiter(int v) {
    _update((s) => s.tablica = s.tablica.copyWith(liczbaLiter: v));
  }

  // ─── Montaz mutations ──────────────────────────────────────────────────────

  void toggleFundament() {
    _update((s) =>
        s.montaz = s.montaz.copyWith(fundamentOn: !s.montaz.fundamentOn));
  }

  void toggleCmentarz() {
    _update((s) =>
        s.montaz = s.montaz.copyWith(cmentarzOn: !s.montaz.cmentarzOn));
  }

  void setMontazField(String field, double value) {
    _update((s) {
      switch (field) {
        case 'fundamentRate':
          s.montaz = s.montaz.copyWith(fundamentRate: value);
          break;
        case 'cmentarzKwota':
          s.montaz = s.montaz.copyWith(cmentarzKwota: value);
          break;
        case 'transportKm':
          s.montaz = s.montaz.copyWith(transportKm: value);
          break;
        case 'transportRate':
          s.montaz = s.montaz.copyWith(transportRate: value);
          break;
      }
    });
  }

  // ─── Markup ────────────────────────────────────────────────────────────────

  void setMarkup(double v) {
    _update((s) => s.markup = v);
  }

  // ─── Client mutations ──────────────────────────────────────────────────────

  void setKlientField(String field, String value) {
    _update((s) {
      switch (field) {
        case 'firstName':
          s.client = s.client.copyWith(firstName: value);
          break;
        case 'lastName':
          s.client = s.client.copyWith(lastName: value);
          break;
        case 'phone':
          s.client = s.client.copyWith(phone: value);
          break;
        case 'email':
          s.client = s.client.copyWith(email: value);
          break;
        case 'notes':
          s.client = s.client.copyWith(notes: value);
          break;
      }
    });
  }

  // ─── Navigation ────────────────────────────────────────────────────────────

  void setStep(int step) {
    _update((s) => s.currentStep = step.clamp(0, 5));
  }

  void nextStep() {
    _update((s) => s.currentStep = (s.currentStep + 1).clamp(0, 5));
  }

  void prevStep() {
    _update((s) => s.currentStep = (s.currentStep - 1).clamp(0, 5));
  }

  // ─── Reset ─────────────────────────────────────────────────────────────────

  void reset() {
    _state = WizardState.initial();
    notifyListeners();
  }
}
