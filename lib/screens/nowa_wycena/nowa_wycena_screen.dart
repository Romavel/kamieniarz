import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../models/quote.dart';
import '../../models/wizard_state.dart';
import '../../providers/quotes_provider.dart';
import '../../providers/wizard_provider.dart';

// ─── Helpers ──────────────────────────────────────────────────────────────────

String formatPrice(int p) {
  final s = p.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
    buf.write(s[i]);
  }
  return '${buf.toString()} zł';
}

String formatArea(double a) {
  return a.toStringAsFixed(2).replaceAll('.', ',');
}

String _schematLabel(String schemat) {
  switch (schemat) {
    case 'slupek-sciana':
      return 'Słupek-ściana';
    case 'tablica':
      return 'Tablica klasyczna';
    case 'serce':
      return 'Serce';
    case 'ksiega':
      return 'Księga';
    default:
      return schemat;
  }
}

const _kStepLabels = [
  'Nagrobek',
  'Materiały',
  'Elementy',
  'Opaska',
  'Tablica',
  'Podsumowanie',
];

const _kMatSwatches = <String, Color>{
  'Bengal Black': Color(0xFF2B2B2E),
  'Bohus Red': Color(0xFF7C4A40),
  'Steel Grey': Color(0xFF6E6E72),
  'Impala': Color(0xFF5A5A60),
  'Granit Strzegom': Color(0xFF9A9A93),
  'Biała Marianna': Color(0xFFE4E0D6),
  'Konglomarmur': Color(0xFF8A8078),
};

const _kAllMaterials = [
  'Bengal Black',
  'Bohus Red',
  'Steel Grey',
  'Impala',
  'Granit Strzegom',
  'Biała Marianna',
  'Konglomarmur',
];

// ─── Screen ───────────────────────────────────────────────────────────────────

class NowaWycenaScreen extends StatelessWidget {
  const NowaWycenaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WizardProvider(),
      child: const _NowaWycenaView(),
    );
  }
}

class _NowaWycenaView extends StatelessWidget {
  const _NowaWycenaView();

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<WizardProvider>();
    final step = prov.state.currentStep;
    final calc = prov.calc();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _StepHeader(currentStep: step, provider: prov),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: _stepContent(context, step, prov, calc),
            ),
          ),
          _StickyFooter(step: step, calc: calc, provider: prov),
        ],
      ),
    );
  }

  Widget _stepContent(
    BuildContext context,
    int step,
    WizardProvider prov,
    WizardCalcResult calc,
  ) {
    switch (step) {
      case 0:
        return _Step0Nagrobek(prov: prov);
      case 1:
        return _Step1Materialy(prov: prov);
      case 2:
        return _Step2Elementy(prov: prov, calc: calc);
      case 3:
        return _Step3Opaska(prov: prov, calc: calc);
      case 4:
        return Column(
          children: [
            _Step4Tablica(prov: prov, calc: calc),
            _Step4MontazSection(prov: prov, calc: calc),
          ],
        );
      case 5:
        return _Step5Podsumowanie(prov: prov, calc: calc);
      default:
        return const SizedBox.shrink();
    }
  }
}

// ─── Header with step tabs ────────────────────────────────────────────────────

class _StepHeader extends StatelessWidget {
  final int currentStep;
  final WizardProvider provider;

  const _StepHeader({required this.currentStep, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardBg,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Nowa wycena',
                style: AppTextStyles.spectral(size: 18),
              ),
              const Spacer(),
              Text(
                '${currentStep + 1}/6',
                style: AppTextStyles.ibmMono(
                  size: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_kStepLabels.length, (i) {
                final active = i == currentStep;
                final done = i < currentStep;
                return Padding(
                  padding: EdgeInsets.only(right: i < _kStepLabels.length - 1 ? 6 : 0),
                  child: GestureDetector(
                    onTap: () => provider.setStep(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(
                        color: active ? AppColors.darkPanel : AppColors.cardBg,
                        border: Border.all(
                          color: active
                              ? AppColors.darkPanel
                              : AppColors.chipBorder,
                        ),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 19,
                            height: 19,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.accent
                                  : done
                                      ? const Color(0xFFD8C9A8)
                                      : const Color(0xFFEFE8DA),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: done
                                ? const Icon(Icons.check,
                                    size: 12, color: Color(0xFF7A6A4D))
                                : Center(
                                    child: Text(
                                      '${i + 1}',
                                      style: AppTextStyles.ibmMono(
                                        size: 11,
                                        weight: FontWeight.w600,
                                        color: active
                                            ? const Color(0xFF211F1C)
                                            : const Color(0xFF7A6A4D),
                                      ),
                                    ),
                                  ),
                          ),
                          if (active) ...[
                            const SizedBox(width: 7),
                            Text(
                              _kStepLabels[i],
                              style: AppTextStyles.ibmSans(
                                size: 12.5,
                                weight: FontWeight.w600,
                                color: AppColors.background,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Sticky footer ────────────────────────────────────────────────────────────

class _StickyFooter extends StatelessWidget {
  final int step;
  final WizardCalcResult calc;
  final WizardProvider provider;

  const _StickyFooter({
    required this.step,
    required this.calc,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final isFirst = step == 0;
    final isLast = step == 5;

    return Container(
      color: AppColors.darkPanel,
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RAZEM BRUTTO',
                      style: AppTextStyles.ibmMono(
                        size: 9.5,
                        letterSpacing: 0.1,
                        color: AppColors.accentLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatPrice(calc.total),
                      style: AppTextStyles.spectral(
                        size: 25,
                        weight: FontWeight.w600,
                        color: AppColors.background,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'netto ${formatPrice(calc.netto)}',
                    style: AppTextStyles.ibmMono(
                      size: 11,
                      color: const Color(0xFFA39C8F),
                    ),
                  ),
                  Text(
                    'narzut ${provider.state.markup.round()}%',
                    style: AppTextStyles.ibmMono(
                      size: 11,
                      color: const Color(0xFFA39C8F),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              GestureDetector(
                onTap: isFirst ? null : () => provider.prevStep(),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 13),
                  decoration: BoxDecoration(
                    color: AppColors.darkPanelLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.chevron_left,
                        size: 18,
                        color: isFirst
                            ? const Color(0xFF6B665E)
                            : const Color(0xFFE0DACE),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Wstecz',
                        style: AppTextStyles.ibmSans(
                          size: 14,
                          weight: FontWeight.w600,
                          color: isFirst
                              ? const Color(0xFF6B665E)
                              : const Color(0xFFE0DACE),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: GestureDetector(
                  onTap: isLast
                      ? () async => _saveQuote(context, provider)
                      : () => provider.nextStep(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isLast ? 'Zapisz wycenę' : 'Dalej',
                          style: AppTextStyles.ibmSans(
                            size: 14.5,
                            weight: FontWeight.w600,
                            color: const Color(0xFF211F1C),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          isLast ? Icons.check : Icons.chevron_right,
                          size: 18,
                          color: const Color(0xFF211F1C),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _saveQuote(BuildContext context, WizardProvider provider) async {
    final result = provider.calc();
    final s = provider.state;
    final now = DateTime.now();

    // Generate sequential-style ID based on timestamp
    final id =
        'WYC-${now.year}-${now.millisecondsSinceEpoch.toString().substring(7)}';
    final date = '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}';
    final client = [s.client.firstName, s.client.lastName]
        .where((p) => p.isNotEmpty)
        .join(' ');

    final category = switch (s.type) {
      'pojedynczy' || 'podwojny' => 'Nagrobek',
      _ => 'Nagrobek',
    };

    final quote = Quote(
      id: id,
      client: client.isNotEmpty ? client : 'Klient',
      date: date,
      category: category,
      status: 'Szkic',
      value: result.total,
    );

    if (context.mounted) {
      await context.read<QuotesProvider>().addQuote(quote);
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Wycena $id zapisana — ${formatPrice(result.total)}',
            style: AppTextStyles.ibmSans(size: 14, color: AppColors.background),
          ),
          backgroundColor: AppColors.darkPanel,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      provider.reset();
    }
  }
}

// ─── Shared widgets ───────────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const _Card({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(13),
      ),
      child: child,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.ibmMono(
          size: 10.5,
          letterSpacing: 0.07,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

class _SelectChip extends StatelessWidget {
  final String label;
  final String? hint;
  final bool active;
  final VoidCallback onTap;
  final Widget? leading;

  const _SelectChip({
    required this.label,
    this.hint,
    required this.active,
    required this.onTap,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: active ? AppColors.darkPanel : AppColors.warmWhite,
          border: Border.all(
            color: active ? AppColors.darkPanel : AppColors.borderLight,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 11),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.ibmSans(
                      size: 13.5,
                      weight: FontWeight.w600,
                      color: active ? AppColors.background : AppColors.textPrimary,
                    ),
                  ),
                  if (hint != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      hint!,
                      style: AppTextStyles.ibmSans(
                        size: 11,
                        color: active
                            ? const Color(0xFFA39C8F)
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberField extends StatefulWidget {
  final String label;
  final double value;
  final String unit;
  final ValueChanged<double> onChanged;
  final bool monoFont;

  const _NumberField({
    required this.label,
    required this.value,
    this.unit = '',
    required this.onChanged,
    this.monoFont = true,
  });

  @override
  State<_NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<_NumberField> {
  late final TextEditingController _ctrl;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: _fmt(widget.value));
  }

  @override
  void didUpdateWidget(_NumberField old) {
    super.didUpdateWidget(old);
    if (!_hasFocus && old.value != widget.value) {
      _ctrl.text = _fmt(widget.value);
    }
  }

  String _fmt(double v) {
    if (v == v.roundToDouble()) return v.round().toString();
    return v.toStringAsFixed(1);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label.isNotEmpty) ...[
          Text(
            widget.label,
            style: AppTextStyles.ibmSans(
              size: 11.5,
              weight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
        ],
        Focus(
          onFocusChange: (f) {
            setState(() => _hasFocus = f);
            if (!f) {
              final v = double.tryParse(
                      _ctrl.text.replaceAll(',', '.')) ??
                  widget.value;
              widget.onChanged(v);
            }
          },
          child: TextField(
            controller: _ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
            ],
            textAlign: TextAlign.center,
            style: widget.monoFont
                ? AppTextStyles.ibmMono(size: 14)
                : AppTextStyles.ibmSans(size: 14),
            decoration: InputDecoration(
              suffixText: widget.unit.isEmpty ? null : widget.unit,
              suffixStyle: AppTextStyles.ibmMono(
                size: 11,
                color: AppColors.textPlaceholder,
              ),
              filled: true,
              fillColor: AppColors.warmWhite,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: AppColors.borderLight),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: AppColors.borderLight),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: AppColors.accent),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TextField extends StatefulWidget {
  final String label;
  final String value;
  final String placeholder;
  final ValueChanged<String> onChanged;

  const _TextField({
    required this.label,
    required this.value,
    this.placeholder = '',
    required this.onChanged,
  });

  @override
  State<_TextField> createState() => _TextFieldState();
}

class _TextFieldState extends State<_TextField> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.ibmSans(
            size: 11.5,
            weight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _ctrl,
          onChanged: widget.onChanged,
          style: AppTextStyles.ibmSans(size: 14),
          decoration: InputDecoration(
            hintText: widget.placeholder,
            hintStyle: AppTextStyles.ibmSans(
              size: 14,
              color: AppColors.textPlaceholder,
            ),
            filled: true,
            fillColor: AppColors.warmWhite,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: AppColors.borderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: AppColors.borderLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: AppColors.accent),
            ),
          ),
        ),
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  final bool value;
  final VoidCallback onToggle;
  final String label;

  const _Toggle({
    required this.value,
    required this.onToggle,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 44,
            height: 25,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: value ? AppColors.toggleOn : AppColors.toggleOff,
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              alignment:
                  value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 19,
                height: 19,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.cardBg,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: AppTextStyles.ibmSans(
              size: 14,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Step 0: Typ nagrobka ─────────────────────────────────────────────────────

class _Step0Nagrobek extends StatelessWidget {
  final WizardProvider prov;

  const _Step0Nagrobek({required this.prov});

  static const _types = [
    ('pojedynczy', 'Pojedynczy', '1 osoba · standard'),
    ('podwojny', 'Podwójny', '2 osoby · szerszy'),
    ('urnowy', 'Urnowy', 'urnowy · mniejszy'),
    ('dzieciecy', 'Dziecięcy', 'dziecięcy'),
  ];

  @override
  Widget build(BuildContext context) {
    final s = prov.state;
    return Column(
      children: [
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel('Typ nagrobka'),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 2.6,
                children: _types.map((t) {
                  final active = s.type == t.$1;
                  return _SelectChip(
                    label: t.$2,
                    hint: t.$3,
                    active: active,
                    onTap: () => prov.setType(t.$1),
                  );
                }).toList(),
              ),
              if (s.type == 'pojedynczy') ...[
                const SizedBox(height: 13),
                Text(
                  'WARIANT',
                  style: AppTextStyles.ibmMono(
                    size: 10.5,
                    letterSpacing: 0.07,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Expanded(
                      child: _SelectChip(
                        label: 'Standardowy',
                        active: s.variant == 'standard',
                        onTap: () => prov.setVariant('standard'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SelectChip(
                        label: 'Na pasku',
                        active: s.variant == 'pasek',
                        onTap: () => prov.setVariant('pasek'),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 13),
              Row(
                children: [
                  Expanded(
                    child: _NumberField(
                      label: 'Długość grobu (cm)',
                      value: s.grobLen,
                      unit: 'cm',
                      onChanged: (v) => prov.setGrobLen(v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _NumberField(
                      label: 'Szerokość (cm)',
                      value: s.grobWid,
                      unit: 'cm',
                      onChanged: (v) => prov.setGrobWid(v),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Step 1: Materiały ────────────────────────────────────────────────────────

class _Step1Materialy extends StatelessWidget {
  final WizardProvider prov;

  const _Step1Materialy({required this.prov});

  @override
  Widget build(BuildContext context) {
    final s = prov.state;
    return Column(
      children: [
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel('Materiał główny'),
              ..._kAllMaterials.map((name) {
                final active = s.mainMaterial == name;
                final swatch = _kMatSwatches[name] ?? const Color(0xFF999999);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GestureDetector(
                    onTap: () => prov.setMainMaterial(name),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 11),
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.darkPanel
                            : AppColors.warmWhite,
                        border: Border.all(
                          color: active
                              ? AppColors.darkPanel
                              : AppColors.borderLight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: swatch,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: Colors.black.withOpacity(0.08)),
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Text(
                              name,
                              style: AppTextStyles.ibmSans(
                                size: 14,
                                weight: FontWeight.w500,
                                color: active
                                    ? AppColors.background
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                          if (active)
                            Icon(Icons.check,
                                size: 16,
                                color: AppColors.accent),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'POMOCNICZE',
                      style: AppTextStyles.ibmMono(
                        size: 10.5,
                        letterSpacing: 0.07,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  Text(
                    'maks. 2 · ${s.auxMaterials.length}',
                    style: AppTextStyles.ibmSans(
                      size: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                'Opcjonalne — możesz przejść dalej.',
                style: AppTextStyles.ibmSans(
                  size: 12,
                  color: const Color(0xFF8B877E),
                ),
              ),
              const SizedBox(height: 12),
              ..._kAllMaterials.map((name) {
                final active = s.auxMaterials.contains(name);
                final isMain = s.mainMaterial == name;
                final disabled =
                    (!active && s.auxMaterials.length >= 2) || isMain;
                final swatch = _kMatSwatches[name] ?? const Color(0xFF999999);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Opacity(
                    opacity: disabled ? 0.4 : 1.0,
                    child: GestureDetector(
                      onTap: disabled
                          ? null
                          : () => prov.toggleAuxMaterial(name),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 13, vertical: 11),
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.darkPanel
                              : AppColors.warmWhite,
                          border: Border.all(
                            color: active
                                ? AppColors.darkPanel
                                : AppColors.borderLight,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: swatch,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                    color: Colors.black.withOpacity(0.08)),
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Text(
                                name,
                                style: AppTextStyles.ibmSans(
                                  size: 14,
                                  weight: FontWeight.w500,
                                  color: active
                                      ? AppColors.background
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            if (active)
                              Icon(Icons.check,
                                  size: 15,
                                  color: active
                                      ? AppColors.accent
                                      : AppColors.textMuted),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Step 2: Elementy ─────────────────────────────────────────────────────────

class _Step2Elementy extends StatelessWidget {
  final WizardProvider prov;
  final WizardCalcResult calc;

  const _Step2Elementy({required this.prov, required this.calc});

  List<String> _availRefs() {
    final s = prov.state;
    final refs = ['main'];
    if (s.auxMaterials.isNotEmpty) refs.add('pom1');
    if (s.auxMaterials.length > 1) refs.add('pom2');
    return refs;
  }

  String _refLabel(String ref) {
    final s = prov.state;
    if (ref == 'pom1') {
      return s.auxMaterials.isNotEmpty ? s.auxMaterials[0] : s.mainMaterial;
    }
    if (ref == 'pom2') {
      return s.auxMaterials.length > 1
          ? s.auxMaterials[1]
          : s.mainMaterial;
    }
    return s.mainMaterial;
  }

  @override
  Widget build(BuildContext context) {
    final s = prov.state;
    final refs = _availRefs();

    return Column(
      children: List.generate(s.levels.length, (li) {
        final group = s.levels[li];
        final lc = li < calc.levelCosts.length
            ? calc.levelCosts[li]
            : LevelCalc(label: group.label, area: 0, cost: 0);

        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        group.label,
                        style: AppTextStyles.spectral(size: 16),
                      ),
                    ),
                    Text(
                      'Grub.',
                      style: AppTextStyles.ibmSans(
                        size: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(width: 7),
                    SizedBox(
                      width: 72,
                      child: _NumberField(
                        label: '',
                        value: group.th,
                        unit: 'cm',
                        onChanged: (v) => prov.setLevelTh(li, v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                // Material selector for level
                if (refs.length > 1) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: refs.map((ref) {
                      final active = group.matRef == ref;
                      final matName = _refLabel(ref);
                      final swatch = _kMatSwatches[matName] ??
                          const Color(0xFF999999);
                      return GestureDetector(
                        onTap: () => prov.setLevelMat(li, ref),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.darkPanel
                                : AppColors.warmWhite,
                            border: Border.all(
                              color: active
                                  ? AppColors.darkPanel
                                  : AppColors.borderLight,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 13,
                                height: 13,
                                decoration: BoxDecoration(
                                  color: swatch,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                      color: Colors.black.withOpacity(0.08)),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                matName,
                                style: AppTextStyles.ibmSans(
                                  size: 12,
                                  weight: FontWeight.w500,
                                  color: active
                                      ? AppColors.background
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                ],
                // Elements
                ...List.generate(group.elements.length, (ei) {
                  final el = group.elements[ei];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: _ElementRow(
                      element: el,
                      levelIndex: li,
                      elemIndex: ei,
                      prov: prov,
                      levelMatRef: group.matRef,
                      levelTh: group.th,
                      availRefs: refs,
                      refLabel: _refLabel,
                    ),
                  );
                }),
                const SizedBox(height: 2),
                Divider(color: AppColors.border, height: 20),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => prov.addElement(li),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add,
                              size: 14, color: Color(0xFF8A6A2C)),
                          const SizedBox(width: 4),
                          Text(
                            'Dodaj element',
                            style: AppTextStyles.ibmSans(
                              size: 12.5,
                              weight: FontWeight.w600,
                              color: const Color(0xFF8A6A2C),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${formatArea(lc.area)} m²  ',
                      style: AppTextStyles.ibmSans(
                        size: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      formatPrice(lc.cost),
                      style: AppTextStyles.ibmSans(
                        size: 12.5,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _ElementRow extends StatefulWidget {
  final WizardElement element;
  final int levelIndex;
  final int elemIndex;
  final WizardProvider prov;
  final String levelMatRef;
  final double levelTh;
  final List<String> availRefs;
  final String Function(String) refLabel;

  const _ElementRow({
    required this.element,
    required this.levelIndex,
    required this.elemIndex,
    required this.prov,
    required this.levelMatRef,
    required this.levelTh,
    required this.availRefs,
    required this.refLabel,
  });

  @override
  State<_ElementRow> createState() => _ElementRowState();
}

class _ElementRowState extends State<_ElementRow> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _wCtrl;
  late final TextEditingController _hCtrl;
  late final TextEditingController _qtyCtrl;
  bool _nameFocused = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.element.name);
    _wCtrl = TextEditingController(text: _fmt(widget.element.w));
    _hCtrl = TextEditingController(text: _fmt(widget.element.h));
    _qtyCtrl = TextEditingController(text: widget.element.qty.toString());
  }

  @override
  void didUpdateWidget(_ElementRow old) {
    super.didUpdateWidget(old);
    if (!_nameFocused && old.element.name != widget.element.name) {
      _nameCtrl.text = widget.element.name;
    }
    if (old.element.w != widget.element.w) {
      _wCtrl.text = _fmt(widget.element.w);
    }
    if (old.element.h != widget.element.h) {
      _hCtrl.text = _fmt(widget.element.h);
    }
    if (old.element.qty != widget.element.qty) {
      _qtyCtrl.text = widget.element.qty.toString();
    }
  }

  String _fmt(double v) {
    if (v == v.roundToDouble()) return v.round().toString();
    return v.toStringAsFixed(1);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _wCtrl.dispose();
    _hCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  InputDecoration _inputDec() => InputDecoration(
        filled: true,
        fillColor: AppColors.warmWhite,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.accent),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final el = widget.element;
    final prov = widget.prov;
    final li = widget.levelIndex;
    final ei = widget.elemIndex;

    // Calculate element cost
    final area = el.w * el.h * el.qty / 1000000;
    final matName = widget.refLabel(el.matRef);
    final cost = (area * prov.pricePerM2(matName, el.th)).round();

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F2EA),
        border: Border.all(color: const Color(0xFFEEE6D8)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Focus(
                  onFocusChange: (f) {
                    setState(() => _nameFocused = f);
                    if (!f) {
                      prov.updateElement(li, ei, name: _nameCtrl.text);
                    }
                  },
                  child: TextField(
                    controller: _nameCtrl,
                    onSubmitted: (v) =>
                        prov.updateElement(li, ei, name: v),
                    style: AppTextStyles.ibmSans(size: 13),
                    decoration: _inputDec().copyWith(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => prov.removeElement(li, ei),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    border:
                        Border.all(color: AppColors.borderLight),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.remove,
                    size: 14,
                    color: Color(0xFFA8705E),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Focus(
                  onFocusChange: (f) {
                    if (!f) {
                      final v = double.tryParse(
                              _wCtrl.text.replaceAll(',', '.')) ??
                          el.w;
                      prov.updateElement(li, ei, w: v);
                    }
                  },
                  child: TextField(
                    controller: _wCtrl,
                    textAlign: TextAlign.center,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'[\d.,]'))
                    ],
                    style: AppTextStyles.ibmMono(size: 13),
                    decoration: _inputDec(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  '×',
                  style: AppTextStyles.ibmSans(
                    size: 12,
                    color: AppColors.textPlaceholder,
                  ),
                ),
              ),
              Expanded(
                child: Focus(
                  onFocusChange: (f) {
                    if (!f) {
                      final v = double.tryParse(
                              _hCtrl.text.replaceAll(',', '.')) ??
                          el.h;
                      prov.updateElement(li, ei, h: v);
                    }
                  },
                  child: TextField(
                    controller: _hCtrl,
                    textAlign: TextAlign.center,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'[\d.,]'))
                    ],
                    style: AppTextStyles.ibmMono(size: 13),
                    decoration: _inputDec(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  '·',
                  style: AppTextStyles.ibmSans(
                    size: 12,
                    color: AppColors.textPlaceholder,
                  ),
                ),
              ),
              SizedBox(
                width: 54,
                child: Focus(
                  onFocusChange: (f) {
                    if (!f) {
                      final v =
                          int.tryParse(_qtyCtrl.text) ?? el.qty;
                      prov.updateElement(li, ei, qty: v);
                    }
                  },
                  child: TextField(
                    controller: _qtyCtrl,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly
                    ],
                    style: AppTextStyles.ibmMono(size: 13),
                    decoration: _inputDec(),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                formatPrice(cost),
                style: AppTextStyles.ibmSans(
                  size: 13,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Step 3: Opaska ───────────────────────────────────────────────────────────

class _Step3Opaska extends StatelessWidget {
  final WizardProvider prov;
  final WizardCalcResult calc;

  const _Step3Opaska({required this.prov, required this.calc});

  static const _kinds = [
    ('wykladziny', 'Wykładziny'),
    ('kostka_granit', 'Kostka granit'),
    ('kostka_betonowa', 'Kostka betonowa'),
    ('posypka', 'Posypka'),
    ('brak', 'Brak'),
  ];

  @override
  Widget build(BuildContext context) {
    final s = prov.state;
    final op = s.opaska;
    final isBrak = op.kind == 'brak';
    final isWykladziny = op.kind == 'wykladziny';
    final isKostka = !isBrak && !isWykladziny;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('Rodzaj opaski'),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: _kinds.map((k) {
              final active = op.kind == k.$1;
              return GestureDetector(
                onTap: () => prov.setOpaskaKind(k.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 13, vertical: 9),
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.darkPanel
                        : AppColors.warmWhite,
                    border: Border.all(
                      color: active
                          ? AppColors.darkPanel
                          : AppColors.borderLight,
                    ),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    k.$2,
                    style: AppTextStyles.ibmSans(
                      size: 12.5,
                      weight: FontWeight.w500,
                      color: active
                          ? AppColors.background
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (isBrak) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F2EA),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  'Bez opaski — nie wliczana.',
                  style: AppTextStyles.ibmSans(
                    size: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 16),
            Text(
              'SZEROKOŚĆ Z KAŻDEJ STRONY (CM)',
              style: AppTextStyles.ibmMono(
                size: 10.5,
                letterSpacing: 0.07,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.8,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _NumberField(
                  label: 'Prawa',
                  value: op.right,
                  unit: 'cm',
                  onChanged: (v) => prov.setOpaskaField('right', v),
                ),
                _NumberField(
                  label: 'Lewa',
                  value: op.left,
                  unit: 'cm',
                  onChanged: (v) => prov.setOpaskaField('left', v),
                ),
                _NumberField(
                  label: 'Przód',
                  value: op.front,
                  unit: 'cm',
                  onChanged: (v) => prov.setOpaskaField('front', v),
                ),
                _NumberField(
                  label: 'Tył',
                  value: op.back,
                  unit: 'cm',
                  onChanged: (v) => prov.setOpaskaField('back', v),
                ),
              ],
            ),
            if (isKostka) ...[
              const SizedBox(height: 14),
              _NumberField(
                label: 'Cena kostki (zł/m²)',
                value: op.kostkaRate,
                unit: 'zł',
                onChanged: (v) => prov.setOpaskaField('kostkaRate', v),
              ),
            ],
            if (isWykladziny) ...[
              const SizedBox(height: 16),
              Text(
                'MATERIAŁ WYKŁADZINY',
                style: AppTextStyles.ibmMono(
                  size: 10.5,
                  letterSpacing: 0.07,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 10),
              _MatRefButtons(
                currentRef: op.matRef,
                prov: prov,
                onSelected: (ref) => prov.setOpaskaMat(ref),
              ),
            ],
            const SizedBox(height: 16),
            Divider(color: AppColors.border, height: 1),
            const SizedBox(height: 13),
            Row(
              children: [
                Text(
                  '${formatArea(calc.oArea)} m²',
                  style: AppTextStyles.ibmSans(
                    size: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                Text(
                  formatPrice(calc.opaskaCost),
                  style: AppTextStyles.ibmSans(
                    size: 15,
                    weight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Step 4: Tablica & Montaż ─────────────────────────────────────────────────

class _Step4Tablica extends StatelessWidget {
  final WizardProvider prov;
  final WizardCalcResult calc;

  const _Step4Tablica({required this.prov, required this.calc});

  static const _schematy = [
    ('slupek-sciana', 'Słupek-ściana', 'tablica 95×65 + słupek 30×110'),
    ('tablica', 'Tablica klasyczna', 'tablica 50×70'),
    ('serce', 'Serce', 'tablica 60×60'),
    ('ksiega', 'Księga', 'tablica 90×50'),
  ];

  static const _literyOptions = [
    ('piaskowane', 'Piaskowane', 'w cenie'),
    ('kute', 'Ręcznie kute', '+18 zł/litera'),
    ('wklejane', 'Wklejane', '+8 zł/litera'),
  ];

  @override
  Widget build(BuildContext context) {
    final s = prov.state;
    final tab = s.tablica;

    return Column(
      children: [
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel('Schemat tablicy'),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 2.4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: _schematy.map((sc) {
                  final active = tab.schemat == sc.$1;
                  return _SelectChip(
                    label: sc.$2,
                    hint: sc.$3,
                    active: active,
                    onTap: () => prov.setSchemat(sc.$1),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel('Elementy i materiał'),
              ...List.generate(tab.elements.length, (ei) {
                final el = tab.elements[ei];
                final area = el.w * el.h / 10000;
                final matName = prov.resolveMat(el.matRef);
                final cost = (area * prov.pricePerM2(matName, 3.0)).round();

                return Padding(
                  padding: const EdgeInsets.only(bottom: 11),
                  child: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F2EA),
                      border: Border.all(color: const Color(0xFFEEE6D8)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                el.label,
                                style: AppTextStyles.ibmSans(
                                  size: 13.5,
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              formatPrice(cost),
                              style: AppTextStyles.ibmSans(
                                size: 13.5,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        Row(
                          children: [
                            Expanded(
                              child: _TablicaElemField(
                                value: el.w,
                                onChanged: (v) => prov
                                    .setTablicaElemField(ei, w: v),
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 7),
                              child: Text(
                                '×',
                                style: AppTextStyles.ibmSans(
                                  size: 12,
                                  color: AppColors.textPlaceholder,
                                ),
                              ),
                            ),
                            Expanded(
                              child: _TablicaElemField(
                                value: el.h,
                                onChanged: (v) => prov
                                    .setTablicaElemField(ei, h: v),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 7),
                              child: Text(
                                'cm',
                                style: AppTextStyles.ibmMono(
                                  size: 11,
                                  color: AppColors.textPlaceholder,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        _MatRefButtons(
                          currentRef: el.matRef,
                          prov: prov,
                          onSelected: (ref) =>
                              prov.setTablicaElemMat(ei, ref),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel('Liternictwo'),
              Row(
                children: _literyOptions.map((o) {
                  final active = tab.litery == o.$1;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                          right: o.$1 != 'wklejane' ? 8 : 0),
                      child: _SelectChip(
                        label: o.$2,
                        hint: o.$3,
                        active: active,
                        onTap: () => prov.setLitery(o.$1),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              _NumberField(
                label: 'Liczba liter',
                value: tab.liczbaLiter.toDouble(),
                onChanged: (v) => prov.setLiczbaLiter(v.round()),
              ),
              const SizedBox(height: 13),
              Divider(color: AppColors.border, height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    tab.litery == 'kute'
                        ? '${tab.liczbaLiter} liter · ${formatPrice(calc.lettersCost)}'
                        : tab.litery == 'wklejane'
                            ? '${tab.liczbaLiter} liter · ${formatPrice(calc.lettersCost)}'
                            : 'Litery piaskowane — w cenie',
                    style: AppTextStyles.ibmSans(
                      size: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formatPrice(calc.tablicaCost + calc.lettersCost),
                    style: AppTextStyles.ibmSans(
                      size: 15,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TablicaElemField extends StatefulWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const _TablicaElemField({required this.value, required this.onChanged});

  @override
  State<_TablicaElemField> createState() => _TablicaElemFieldState();
}

class _TablicaElemFieldState extends State<_TablicaElemField> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: _fmt(widget.value));
  }

  @override
  void didUpdateWidget(_TablicaElemField old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _ctrl.text = _fmt(widget.value);
    }
  }

  String _fmt(double v) {
    if (v == v.roundToDouble()) return v.round().toString();
    return v.toStringAsFixed(1);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (f) {
        if (!f) {
          final v = double.tryParse(_ctrl.text.replaceAll(',', '.')) ??
              widget.value;
          widget.onChanged(v);
        }
      },
      child: TextField(
        controller: _ctrl,
        textAlign: TextAlign.center,
        keyboardType:
            const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))
        ],
        style: AppTextStyles.ibmMono(size: 13),
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.warmWhite,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.borderLight),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.borderLight),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.accent),
          ),
        ),
      ),
    );
  }
}

// ─── Shared material ref buttons ──────────────────────────────────────────────

class _MatRefButtons extends StatelessWidget {
  final String currentRef;
  final WizardProvider prov;
  final ValueChanged<String> onSelected;

  const _MatRefButtons({
    required this.currentRef,
    required this.prov,
    required this.onSelected,
  });

  String _refLabel(String ref) {
    final s = prov.state;
    if (ref == 'pom1') {
      return s.auxMaterials.isNotEmpty ? s.auxMaterials[0] : s.mainMaterial;
    }
    if (ref == 'pom2') {
      return s.auxMaterials.length > 1
          ? s.auxMaterials[1]
          : s.mainMaterial;
    }
    return s.mainMaterial;
  }

  List<String> _availRefs() {
    final s = prov.state;
    final refs = ['main'];
    if (s.auxMaterials.isNotEmpty) refs.add('pom1');
    if (s.auxMaterials.length > 1) refs.add('pom2');
    return refs;
  }

  @override
  Widget build(BuildContext context) {
    final refs = _availRefs();
    return Wrap(
      spacing: 5,
      runSpacing: 5,
      children: refs.map((ref) {
        final active = currentRef == ref;
        final matName = _refLabel(ref);
        final swatch =
            _kMatSwatches[matName] ?? const Color(0xFF999999);
        return GestureDetector(
          onTap: () => onSelected(ref),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding:
                const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: active ? AppColors.darkPanel : AppColors.warmWhite,
              border: Border.all(
                color:
                    active ? AppColors.darkPanel : AppColors.borderLight,
              ),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: swatch,
                    borderRadius: BorderRadius.circular(3),
                    border:
                        Border.all(color: Colors.black.withOpacity(0.08)),
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  matName,
                  style: AppTextStyles.ibmSans(
                    size: 11.5,
                    weight: FontWeight.w500,
                    color: active
                        ? AppColors.background
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Step 4: Montaż section (shown below Tablica in step 4) ─────────────────

class _Step4MontazSection extends StatelessWidget {
  final WizardProvider prov;
  final WizardCalcResult calc;

  const _Step4MontazSection({required this.prov, required this.calc});

  @override
  Widget build(BuildContext context) {
    final s = prov.state;
    final montaz = s.montaz;

    return Column(
      children: [
        const SizedBox(height: 14),
        _Card(
          child: Column(
            children: [
              Row(
                children: [
                  _Toggle(
                    value: montaz.fundamentOn,
                    onToggle: () => prov.toggleFundament(),
                    label: 'Fundament',
                  ),
                  const Spacer(),
                  Text(
                    formatPrice(calc.fundamentCost),
                    style: AppTextStyles.ibmSans(
                      size: 14,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (montaz.fundamentOn) ...[
                const SizedBox(height: 10),
                Text(
                  'Auto: ${formatArea(calc.oArea)} m² × 0,6 = ${formatArea(calc.autoVol)} m³',
                  style: AppTextStyles.ibmSans(
                    size: 11.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _NumberField(
                        label: 'Objętość (m³)',
                        value: calc.autoVol,
                        unit: 'm³',
                        onChanged: (_) {},
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _NumberField(
                        label: 'Stawka (zł/m³)',
                        value: montaz.fundamentRate,
                        unit: 'zł',
                        onChanged: (v) =>
                            prov.setMontazField('fundamentRate', v),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Card(
          child: Column(
            children: [
              Row(
                children: [
                  _Toggle(
                    value: montaz.cmentarzOn,
                    onToggle: () => prov.toggleCmentarz(),
                    label: 'Montaż na cmentarzu',
                  ),
                  const Spacer(),
                  Text(
                    formatPrice(calc.cmentarzCost),
                    style: AppTextStyles.ibmSans(
                      size: 14,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (montaz.cmentarzOn) ...[
                const SizedBox(height: 12),
                _NumberField(
                  label: 'Kwota (zł)',
                  value: montaz.cmentarzKwota,
                  unit: 'zł',
                  onChanged: (v) =>
                      prov.setMontazField('cmentarzKwota', v),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Transport',
                          style: AppTextStyles.ibmSans(
                            size: 14,
                            weight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'dojazd w obie strony (×2)',
                          style: AppTextStyles.ibmSans(
                            size: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatPrice(calc.transportCost),
                    style: AppTextStyles.ibmSans(
                      size: 14,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  Expanded(
                    child: _NumberField(
                      label: 'Odległość (km)',
                      value: montaz.transportKm,
                      unit: 'km',
                      onChanged: (v) =>
                          prov.setMontazField('transportKm', v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _NumberField(
                      label: 'Stawka (zł/km)',
                      value: montaz.transportRate,
                      unit: 'zł',
                      onChanged: (v) =>
                          prov.setMontazField('transportRate', v),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Step 5: Podsumowanie ─────────────────────────────────────────────────────

class _Step5Podsumowanie extends StatelessWidget {
  final WizardProvider prov;
  final WizardCalcResult calc;

  const _Step5Podsumowanie({required this.prov, required this.calc});

  static const _narzutPresets = [0, 10, 15, 20, 25];

  @override
  Widget build(BuildContext context) {
    final s = prov.state;

    return Column(
      children: [
        // Price breakdown
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel('Pozycje wyceny'),
              // Level costs
              ...List.generate(calc.levelCosts.length, (i) {
                final lc = calc.levelCosts[i];
                return _SummaryRow(
                  label: lc.label,
                  detail: '${formatArea(lc.area)} m²',
                  amount: lc.cost,
                );
              }),
              _SummaryRow(
                label: 'Opaska',
                detail: s.opaska.kind == 'brak'
                    ? 'brak'
                    : '${formatArea(calc.oArea)} m²',
                amount: calc.opaskaCost,
              ),
              _SummaryRow(
                label: 'Tablica i litery',
                detail: _schematLabel(s.tablica.schemat),
                amount: calc.tablicaCost + calc.lettersCost,
              ),
              _SummaryRow(
                label: 'Montaż i transport',
                detail: 'transport ${s.montaz.transportKm.round()} km ×2',
                amount: calc.montazCost,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Suma netto',
                    style: AppTextStyles.ibmSans(
                      size: 13.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formatPrice(calc.netto),
                    style: AppTextStyles.ibmMono(
                      size: 14,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Markup selector
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: const _SectionLabel('Narzut / marża'),
                  ),
                  Text(
                    formatPrice(calc.narzut),
                    style: AppTextStyles.ibmMono(
                      size: 13,
                      weight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: _narzutPresets.map((p) {
                  final active = s.markup.round() == p;
                  return GestureDetector(
                    onTap: () => prov.setMarkup(p.toDouble()),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 8),
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.darkPanel
                            : AppColors.cardBg,
                        border: Border.all(
                          color: active
                              ? AppColors.darkPanel
                              : AppColors.borderLight,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$p%',
                        style: AppTextStyles.ibmMono(
                          size: 12.5,
                          weight: FontWeight.w600,
                          color: active
                              ? AppColors.background
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Slider(
                value: s.markup.clamp(0, 50),
                min: 0,
                max: 50,
                divisions: 50,
                activeColor: AppColors.accent,
                inactiveColor: AppColors.border,
                onChanged: (v) => prov.setMarkup(v),
              ),
              const SizedBox(height: 4),
              Text(
                'Cena brutto nie zawiera podatku VAT — wystawiasz faktury samodzielnie.',
                style: AppTextStyles.ibmSans(
                  size: 11.5,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Total highlight
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.darkPanel,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'RAZEM',
                    style: AppTextStyles.ibmMono(
                      size: 10.5,
                      letterSpacing: 0.1,
                      color: AppColors.accentLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatPrice(calc.total),
                    style: AppTextStyles.spectral(
                      size: 28,
                      weight: FontWeight.w600,
                      color: AppColors.background,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'netto ${formatPrice(calc.netto)}',
                    style: AppTextStyles.ibmMono(
                      size: 11,
                      color: const Color(0xFFA39C8F),
                    ),
                  ),
                  Text(
                    'narzut ${formatPrice(calc.narzut)}',
                    style: AppTextStyles.ibmMono(
                      size: 11,
                      color: const Color(0xFFA39C8F),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Client form
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel('Dane klienta'),
              Row(
                children: [
                  Expanded(
                    child: _TextField(
                      label: 'Imię',
                      value: s.client.firstName,
                      placeholder: 'np. Jan',
                      onChanged: (v) =>
                          prov.setKlientField('firstName', v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _TextField(
                      label: 'Nazwisko',
                      value: s.client.lastName,
                      placeholder: 'np. Kowalski',
                      onChanged: (v) =>
                          prov.setKlientField('lastName', v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              _TextField(
                label: 'Telefon',
                value: s.client.phone,
                placeholder: 'np. 600 123 456',
                onChanged: (v) => prov.setKlientField('phone', v),
              ),
              const SizedBox(height: 11),
              _TextField(
                label: 'E-mail',
                value: s.client.email,
                placeholder: 'np. kowalski@example.com',
                onChanged: (v) => prov.setKlientField('email', v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String detail;
  final int amount;

  const _SummaryRow({
    required this.label,
    required this.detail,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFF1EBE0)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.ibmSans(
                    size: 13.5,
                    weight: FontWeight.w500,
                  ),
                ),
                if (detail.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: AppTextStyles.ibmMono(
                      size: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            formatPrice(amount),
            style: AppTextStyles.spectral(
              size: 15,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
