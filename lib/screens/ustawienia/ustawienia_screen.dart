import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../providers/settings_provider.dart';

class UstawieniaScreen extends StatefulWidget {
  const UstawieniaScreen({super.key});

  @override
  State<UstawieniaScreen> createState() => _UstawieniaScreenState();
}

class _UstawieniaScreenState extends State<UstawieniaScreen> {
  // Section 1 — Firma
  late TextEditingController _companyNameCtrl;
  late TextEditingController _nipCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;

  // Section 2 — Cennik
  late TextEditingController _letterKutaCtrl;
  late TextEditingController _lampionCtrl;
  late TextEditingController _kostkaGranitCtrl;
  late TextEditingController _kostkaBetonowaCtrl;
  late TextEditingController _kostkaPosypkaCtrl;
  late TextEditingController _transportRateCtrl;
  late TextEditingController _fundamentRateCtrl;

  // Section 3 — Kalkulacja
  late TextEditingController _defaultMarkupCtrl;
  late TextEditingController _vatCtrl;

  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final s = context.read<SettingsProvider>().settings;
      _companyNameCtrl = TextEditingController(text: s.companyName);
      _nipCtrl = TextEditingController(text: s.nip);
      _phoneCtrl = TextEditingController(text: s.phone);
      _emailCtrl = TextEditingController(text: s.email);

      _letterKutaCtrl =
          TextEditingController(text: _fmt(s.letterKuta));
      _lampionCtrl = TextEditingController(text: _fmt(s.lampion));
      _kostkaGranitCtrl =
          TextEditingController(text: _fmt(s.kostkaGranit));
      _kostkaBetonowaCtrl =
          TextEditingController(text: _fmt(s.kostkaBetonowa));
      _kostkaPosypkaCtrl =
          TextEditingController(text: _fmt(s.kostkaPosypka));
      _transportRateCtrl =
          TextEditingController(text: _fmt(s.transportRate));
      _fundamentRateCtrl =
          TextEditingController(text: _fmt(s.fundamentRate));

      _defaultMarkupCtrl =
          TextEditingController(text: _fmt(s.defaultMarkup));
      _vatCtrl = TextEditingController(text: _fmt(s.vat));
    }
  }

  @override
  void dispose() {
    _companyNameCtrl.dispose();
    _nipCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _letterKutaCtrl.dispose();
    _lampionCtrl.dispose();
    _kostkaGranitCtrl.dispose();
    _kostkaBetonowaCtrl.dispose();
    _kostkaPosypkaCtrl.dispose();
    _transportRateCtrl.dispose();
    _fundamentRateCtrl.dispose();
    _defaultMarkupCtrl.dispose();
    _vatCtrl.dispose();
    super.dispose();
  }

  String _fmt(double v) {
    if (v == v.truncateToDouble()) {
      return v.toInt().toString();
    }
    return v.toString();
  }

  double _parseDouble(String text) =>
      double.tryParse(text.replaceAll(',', '.')) ?? 0.0;

  void _applyToProvider(SettingsProvider provider) {
    provider.setField('companyName', _companyNameCtrl.text.trim());
    provider.setField('nip', _nipCtrl.text.trim());
    provider.setField('phone', _phoneCtrl.text.trim());
    provider.setField('email', _emailCtrl.text.trim());
    provider.setField('letterKuta', _parseDouble(_letterKutaCtrl.text));
    provider.setField('lampion', _parseDouble(_lampionCtrl.text));
    provider.setField('kostkaGranit', _parseDouble(_kostkaGranitCtrl.text));
    provider.setField('kostkaBetonowa', _parseDouble(_kostkaBetonowaCtrl.text));
    provider.setField('kostkaPosypka', _parseDouble(_kostkaPosypkaCtrl.text));
    provider.setField('transportRate', _parseDouble(_transportRateCtrl.text));
    provider.setField('fundamentRate', _parseDouble(_fundamentRateCtrl.text));
    provider.setField('defaultMarkup', _parseDouble(_defaultMarkupCtrl.text));
    provider.setField('vat', _parseDouble(_vatCtrl.text));
  }

  void _onSave() {
    final provider = context.read<SettingsProvider>();
    _applyToProvider(provider);
    provider.save();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.darkPanel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 2),
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline,
                color: AppColors.accent, size: 18),
            const SizedBox(width: 10),
            Text(
              'Ustawienia zostały zapisane',
              style: AppTextStyles.ibmSans(
                  size: 13.5, color: const Color(0xFFF4EFE7)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SettingsProvider>();
    final dirty = provider.hasUnsavedChanges;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _Header(dirty: dirty, onSave: _onSave),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _FirmaSection(
                    companyNameCtrl: _companyNameCtrl,
                    nipCtrl: _nipCtrl,
                    phoneCtrl: _phoneCtrl,
                    emailCtrl: _emailCtrl,
                    onChange: () => _markDirty(provider),
                  ),
                  const SizedBox(height: 20),
                  _CennikSection(
                    letterKutaCtrl: _letterKutaCtrl,
                    lampionCtrl: _lampionCtrl,
                    kostkaGranitCtrl: _kostkaGranitCtrl,
                    kostkaBetonowaCtrl: _kostkaBetonowaCtrl,
                    kostkaPosypkaCtrl: _kostkaPosypkaCtrl,
                    transportRateCtrl: _transportRateCtrl,
                    fundamentRateCtrl: _fundamentRateCtrl,
                    onChange: () => _markDirty(provider),
                  ),
                  const SizedBox(height: 20),
                  _KalkulacjaSection(
                    defaultMarkupCtrl: _defaultMarkupCtrl,
                    vatCtrl: _vatCtrl,
                    onChange: () => _markDirty(provider),
                  ),
                  const SizedBox(height: 28),
                  _SaveButton(onSave: _onSave),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _markDirty(SettingsProvider provider) {
    _applyToProvider(provider);
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  final bool dirty;
  final VoidCallback onSave;

  const _Header({required this.dirty, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 20, 20),
      decoration: const BoxDecoration(
        color: AppColors.cardBg,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ustawienia', style: AppTextStyles.screenTitle),
                const SizedBox(height: 2),
                Text(
                  'Dane firmy, stawki i parametry wyceny',
                  style: AppTextStyles.screenSubtitle,
                ),
              ],
            ),
          ),
          if (dirty) ...[
            Text(
              'Niezapisane zmiany',
              style: AppTextStyles.ibmSans(
                size: 13,
                color: const Color(0xFF8A6A2C),
              ),
            ),
            const SizedBox(width: 12),
          ],
          _HeaderSaveButton(onSave: onSave),
        ],
      ),
    );
  }
}

class _HeaderSaveButton extends StatefulWidget {
  final VoidCallback onSave;
  const _HeaderSaveButton({required this.onSave});

  @override
  State<_HeaderSaveButton> createState() => _HeaderSaveButtonState();
}

class _HeaderSaveButtonState extends State<_HeaderSaveButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onSave,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.accent : AppColors.darkPanel,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_rounded,
                size: 15,
                color: _hovered
                    ? const Color(0xFF211F1C)
                    : const Color(0xFFF4EFE7),
              ),
              const SizedBox(width: 8),
              Text(
                'Zapisz zmiany',
                style: AppTextStyles.ibmSans(
                  size: 14,
                  weight: FontWeight.w600,
                  color: _hovered
                      ? const Color(0xFF211F1C)
                      : const Color(0xFFF4EFE7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section card shell
// ---------------------------------------------------------------------------

class _SectionCard extends StatelessWidget {
  final Widget icon;
  final String title;
  final String subtitle;
  final Widget body;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        border: Border.all(color: AppColors.border, width: 1),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.accentBg,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Center(child: icon),
              ),
              const SizedBox(width: 11),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.spectral(
                      size: 18,
                      weight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.ibmSans(
                      size: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          body,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Input decoration helper
// ---------------------------------------------------------------------------

InputDecoration _inputDecoration({
  required String label,
  String? suffix,
  bool mono = false,
}) {
  return InputDecoration(
    labelText: label,
    labelStyle: AppTextStyles.ibmSans(
      size: 12.5,
      weight: FontWeight.w500,
      color: AppColors.textSecondary,
    ),
    floatingLabelBehavior: FloatingLabelBehavior.always,
    floatingLabelStyle: AppTextStyles.ibmSans(
      size: 12.5,
      weight: FontWeight.w500,
      color: AppColors.textSecondary,
    ),
    suffixText: suffix,
    suffixStyle: AppTextStyles.ibmSans(
      size: 12.5,
      color: AppColors.textPlaceholder,
    ),
    contentPadding:
        const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
    filled: true,
    fillColor: AppColors.warmWhite,
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.borderLight, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.borderLight, width: 1),
    ),
  );
}

TextStyle _inputTextStyle({bool mono = false}) => mono
    ? AppTextStyles.ibmMono(size: 14)
    : AppTextStyles.ibmSans(size: 14);

// ---------------------------------------------------------------------------
// Section 1 — Firma
// ---------------------------------------------------------------------------

class _FirmaSection extends StatelessWidget {
  final TextEditingController companyNameCtrl;
  final TextEditingController nipCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController emailCtrl;
  final VoidCallback onChange;

  const _FirmaSection({
    required this.companyNameCtrl,
    required this.nipCtrl,
    required this.phoneCtrl,
    required this.emailCtrl,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: const Icon(Icons.business_outlined,
          size: 18, color: Color(0xFF8A6A2C)),
      title: 'Dane firmy',
      subtitle: 'Pojawiają się w nagłówku i na ofertach',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: companyNameCtrl,
            onChanged: (_) => onChange(),
            style: _inputTextStyle(),
            decoration: _inputDecoration(label: 'Nazwa firmy'),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: nipCtrl,
                  onChanged: (_) => onChange(),
                  style: _inputTextStyle(mono: true),
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration(label: 'NIP'),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: TextFormField(
                  controller: phoneCtrl,
                  onChanged: (_) => onChange(),
                  style: _inputTextStyle(),
                  keyboardType: TextInputType.phone,
                  decoration: _inputDecoration(label: 'Telefon'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: emailCtrl,
            onChanged: (_) => onChange(),
            style: _inputTextStyle(),
            keyboardType: TextInputType.emailAddress,
            decoration: _inputDecoration(label: 'E-mail'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section 2 — Cennik
// ---------------------------------------------------------------------------

class _CennikSection extends StatelessWidget {
  final TextEditingController letterKutaCtrl;
  final TextEditingController lampionCtrl;
  final TextEditingController kostkaGranitCtrl;
  final TextEditingController kostkaBetonowaCtrl;
  final TextEditingController kostkaPosypkaCtrl;
  final TextEditingController transportRateCtrl;
  final TextEditingController fundamentRateCtrl;
  final VoidCallback onChange;

  const _CennikSection({
    required this.letterKutaCtrl,
    required this.lampionCtrl,
    required this.kostkaGranitCtrl,
    required this.kostkaBetonowaCtrl,
    required this.kostkaPosypkaCtrl,
    required this.transportRateCtrl,
    required this.fundamentRateCtrl,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: const Icon(Icons.payments_outlined,
          size: 18, color: Color(0xFF8A6A2C)),
      title: 'Stawki i ceny',
      subtitle: 'Używane w kreatorze Nowej wyceny do liczenia',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SubgroupLabel('Liternictwo i zdobienia'),
          const SizedBox(height: 12),
          _RateGrid(
            items: [
              _RateItem(
                  ctrl: letterKutaCtrl,
                  label: 'Litery kute',
                  unit: 'zł/szt',
                  onChange: onChange),
              _RateItem(
                  ctrl: lampionCtrl,
                  label: 'Lampion',
                  unit: 'zł/szt',
                  onChange: onChange),
            ],
          ),
          const SizedBox(height: 20),
          _SubgroupLabel('Opaska — kostka (zł/m²)'),
          const SizedBox(height: 12),
          _RateGrid(
            items: [
              _RateItem(
                  ctrl: kostkaGranitCtrl,
                  label: 'Kostka granit',
                  unit: 'zł/m²',
                  onChange: onChange),
              _RateItem(
                  ctrl: kostkaBetonowaCtrl,
                  label: 'Kostka betonowa',
                  unit: 'zł/m²',
                  onChange: onChange),
              _RateItem(
                  ctrl: kostkaPosypkaCtrl,
                  label: 'Posypka',
                  unit: 'zł/m²',
                  onChange: onChange),
            ],
          ),
          const SizedBox(height: 20),
          _SubgroupLabel('Montaż, transport i fundament'),
          const SizedBox(height: 12),
          _RateGrid(
            items: [
              _RateItem(
                  ctrl: transportRateCtrl,
                  label: 'Transport (PLN/km)',
                  unit: 'zł/km',
                  onChange: onChange),
              _RateItem(
                  ctrl: fundamentRateCtrl,
                  label: 'Fundament (PLN/m³)',
                  unit: 'zł/m³',
                  onChange: onChange),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubgroupLabel extends StatelessWidget {
  final String text;
  const _SubgroupLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.ibmMono(
        size: 11,
        letterSpacing: 0.07,
        color: const Color(0xFF9B968C),
      ),
    );
  }
}

class _RateItem {
  final TextEditingController ctrl;
  final String label;
  final String unit;
  final VoidCallback onChange;

  const _RateItem({
    required this.ctrl,
    required this.label,
    required this.unit,
    required this.onChange,
  });
}

class _RateGrid extends StatelessWidget {
  final List<_RateItem> items;
  const _RateGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final double colWidth =
          (constraints.maxWidth - 14 * 2) / 3;
      final rows = <Widget>[];
      for (var i = 0; i < items.length; i += 3) {
        final rowItems = items.skip(i).take(3).toList();
        rows.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var j = 0; j < rowItems.length; j++) ...[
                if (j > 0) const SizedBox(width: 14),
                SizedBox(
                  width: colWidth,
                  child: _RateField(item: rowItems[j]),
                ),
              ],
              // fill remaining space if row is not full
              if (rowItems.length < 3)
                Spacer(flex: 3 - rowItems.length),
            ],
          ),
        );
        if (i + 3 < items.length) rows.add(const SizedBox(height: 14));
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rows,
      );
    });
  }
}

class _RateField extends StatelessWidget {
  final _RateItem item;
  const _RateField({required this.item});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: item.ctrl,
      onChanged: (_) => item.onChange(),
      style: AppTextStyles.ibmMono(size: 14),
      keyboardType:
          const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
      ],
      decoration: _inputDecoration(
        label: item.label,
        suffix: item.unit,
        mono: true,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section 3 — Kalkulacja
// ---------------------------------------------------------------------------

class _KalkulacjaSection extends StatelessWidget {
  final TextEditingController defaultMarkupCtrl;
  final TextEditingController vatCtrl;
  final VoidCallback onChange;

  const _KalkulacjaSection({
    required this.defaultMarkupCtrl,
    required this.vatCtrl,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: const Icon(Icons.receipt_outlined,
          size: 18, color: Color(0xFF8A6A2C)),
      title: 'Parametry wyceny',
      subtitle: 'Marża i podatek stosowane w kalkulacjach',
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              controller: defaultMarkupCtrl,
              onChanged: (_) => onChange(),
              style: AppTextStyles.ibmMono(size: 14),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: _inputDecoration(
                label: 'Marża domyślna',
                suffix: '%',
                mono: true,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: TextFormField(
              controller: vatCtrl,
              onChanged: (_) => onChange(),
              style: AppTextStyles.ibmMono(size: 14),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: _inputDecoration(
                label: 'VAT',
                suffix: '%',
                mono: true,
              ),
            ),
          ),
          // keep layout symmetric with cennik grid (3 col grid)
          const Expanded(child: SizedBox()),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom save button
// ---------------------------------------------------------------------------

class _SaveButton extends StatefulWidget {
  final VoidCallback onSave;
  const _SaveButton({required this.onSave});

  @override
  State<_SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<_SaveButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onSave,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 50,
          decoration: BoxDecoration(
            color: _hovered
                ? AppColors.accent.withAlpha(230)
                : AppColors.accent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_rounded,
                  size: 18, color: Color(0xFFFFFDF9)),
              const SizedBox(width: 10),
              Text(
                'Zapisz ustawienia',
                style: AppTextStyles.ibmSans(
                  size: 15,
                  weight: FontWeight.w600,
                  color: const Color(0xFFFFFDF9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
