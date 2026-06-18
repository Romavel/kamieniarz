import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../models/stone_material.dart';
import '../../providers/materials_provider.dart';

class MaterialyScreen extends StatelessWidget {
  const MaterialyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MaterialsProvider>(
      builder: (context, provider, _) {
        return switch (provider.matView) {
          MatViewMode.list => _ListView(provider: provider),
          MatViewMode.add => _FormView(provider: provider, mode: MatViewMode.add),
          MatViewMode.edit => _FormView(provider: provider, mode: MatViewMode.edit),
        };
      },
    );
  }
}

// ─────────────────────────────────────────────
// LIST VIEW
// ─────────────────────────────────────────────

class _ListView extends StatelessWidget {
  const _ListView({required this.provider});

  final MaterialsProvider provider;

  @override
  Widget build(BuildContext context) {
    final materials = provider.filtered;
    final categories = provider.categories;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _SliverHeader(provider: provider),
          SliverToBoxAdapter(
            child: _SearchBar(provider: provider),
          ),
          SliverToBoxAdapter(
            child: _CategoryChips(
              categories: categories,
              selected: provider.categoryFilter,
              onSelect: (cat) => provider.setCategory(cat),
            ),
          ),
          if (materials.isEmpty)
            const SliverFillRemaining(
              child: _EmptyState(),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.separated(
                itemCount: materials.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) => _MaterialCard(material: materials[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class _SliverHeader extends StatelessWidget {
  const _SliverHeader({required this.provider});

  final MaterialsProvider provider;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Materiały',
              style: AppTextStyles.spectral(
                size: 26,
                weight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            _DarkButton(
              label: 'Dodaj',
              icon: _PlusIcon(),
              onTap: () => provider.setMatView(MatViewMode.add),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatefulWidget {
  const _SearchBar({required this.provider});

  final MaterialsProvider provider;

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  late final TextEditingController _controller;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.provider.searchQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 8),
      child: Focus(
        onFocusChange: (v) => setState(() => _focused = v),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _focused ? AppColors.accent : AppColors.borderLight,
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(
                Icons.search_rounded,
                size: 17,
                color: AppColors.textPlaceholder,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TextField(
                  controller: _controller,
                  style: AppTextStyles.ibmSans(
                    size: 14,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Szukaj kamienia lub kraju…',
                    hintStyle: AppTextStyles.ibmSans(
                      size: 14,
                      color: AppColors.textPlaceholder,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                  onChanged: widget.provider.setSearch,
                ),
              ),
              if (_controller.text.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    _controller.clear();
                    widget.provider.setSearch('');
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                  ),
                )
              else
                const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.categories,
    required this.selected,
    required this.onSelect,
  });

  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(18, 2, 18, 12),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final cat = categories[i];
          final active = cat == selected;
          return GestureDetector(
            onTap: () => onSelect(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: active ? AppColors.darkPanel : AppColors.cardBg,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: active ? AppColors.darkPanel : AppColors.borderLight,
                ),
              ),
              child: Text(
                cat,
                style: AppTextStyles.ibmSans(
                  size: 12.5,
                  weight: FontWeight.w500,
                  color: active
                      ? const Color(0xFFF4EFE7)
                      : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MaterialCard extends StatelessWidget {
  const _MaterialCard({required this.material});

  final StoneMaterial material;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        border: Border(
          left: BorderSide(color: material.swatchColor, width: 3),
          top: BorderSide(color: AppColors.border),
          right: BorderSide(color: AppColors.border),
          bottom: BorderSide(color: AppColors.border),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: swatch + name/code + category chip
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _Swatch(color: material.swatchColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        material.name,
                        style: AppTextStyles.ibmSans(
                          size: 15,
                          weight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${material.code} · ${material.country}',
                        style: AppTextStyles.ibmMono(
                          size: 11,
                          color: const Color(0xFF9B968C),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _CategoryChip(category: material.category),
              ],
            ),
            // Thickness chips
            if (material.thicknesses.isNotEmpty) ...[
              const SizedBox(height: 11),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: material.thicknesses
                    .map((t) => _ThicknessChip(thickness: t))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: Colors.black.withOpacity(0.08),
          width: 0.5,
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.matCatBg(category),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        category,
        style: AppTextStyles.ibmSans(
          size: 11,
          weight: FontWeight.w600,
          color: AppColors.matCatFg(category),
        ),
      ),
    );
  }
}

class _ThicknessChip extends StatelessWidget {
  const _ThicknessChip({required this.thickness});

  final ThicknessPrice thickness;

  String _formatPrice(int price) {
    final s = price.toString();
    final buf = StringBuffer();
    final offset = s.length % 3;
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (i - offset) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return '${buf.toString()} zł/m²';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.chipBg,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: AppColors.chipBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '${thickness.cm}cm',
            style: AppTextStyles.ibmMono(
              size: 10.5,
              weight: FontWeight.w500,
              color: const Color(0xFF8A6A2C),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            _formatPrice(thickness.pricePerM2),
            style: AppTextStyles.ibmSans(
              size: 11.5,
              weight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.layers_outlined,
              size: 48,
              color: AppColors.textMuted.withOpacity(0.5),
            ),
            const SizedBox(height: 12),
            Text(
              'Brak materiałów dla podanych kryteriów.',
              style: AppTextStyles.ibmSans(
                size: 14,
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// FORM VIEW (Add / Edit)
// ─────────────────────────────────────────────

class _FormView extends StatefulWidget {
  const _FormView({required this.provider, required this.mode});

  final MaterialsProvider provider;
  final MatViewMode mode;

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _countryCtrl;
  late String _category;
  late Color _swatchColor;
  late List<_ThicknessRow> _thicknessRows;

  static const _categories = ['Granit', 'Marmur', 'Konglomerat', 'Piaskowiec'];

  bool get _isEdit => widget.mode == MatViewMode.edit;

  @override
  void initState() {
    super.initState();
    final m = widget.provider.editingMaterial;
    _nameCtrl = TextEditingController(text: _isEdit ? (m?.name ?? '') : '');
    _countryCtrl = TextEditingController(text: _isEdit ? (m?.country ?? '') : '');
    _category = _isEdit ? (m?.category ?? 'Granit') : 'Granit';
    _swatchColor = _isEdit ? (m?.swatchColor ?? const Color(0xFF6E6E72)) : const Color(0xFF6E6E72);
    _thicknessRows = _isEdit && m != null
        ? m.thicknesses
            .map((t) => _ThicknessRow(cm: t.cm, price: t.pricePerM2.toString()))
            .toList()
        : [_ThicknessRow()];
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _countryCtrl.dispose();
    for (final row in _thicknessRows) {
      row.dispose();
    }
    super.dispose();
  }

  void _addThickness() {
    setState(() => _thicknessRows.add(_ThicknessRow()));
  }

  void _removeThickness(int index) {
    setState(() {
      _thicknessRows[index].dispose();
      if (_thicknessRows.length > 1) {
        _thicknessRows.removeAt(index);
      } else {
        _thicknessRows[0] = _ThicknessRow();
      }
    });
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Podaj nazwę kamienia.')),
      );
      return;
    }

    final thicknesses = _thicknessRows
        .where((r) => r.cmController.text.trim().isNotEmpty)
        .map((r) => ThicknessPrice(
              cm: r.cmController.text.trim(),
              pricePerM2: int.tryParse(r.priceController.text.trim()) ?? 0,
            ))
        .toList();

    if (thicknesses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dodaj co najmniej jedną grubość.')),
      );
      return;
    }

    if (_isEdit) {
      final existing = widget.provider.editingMaterial;
      if (existing != null) {
        widget.provider.updateMaterial(StoneMaterial(
          id: existing.id,
          name: name,
          code: existing.code,
          category: _category,
          country: _countryCtrl.text.trim().isEmpty ? '—' : _countryCtrl.text.trim(),
          swatchColor: _swatchColor,
          thicknesses: thicknesses,
        ));
      }
    } else {
      final prefix = {
            'Granit': 'GRA',
            'Marmur': 'MAR',
            'Konglomerat': 'KON',
            'Piaskowiec': 'PIA',
          }[_category] ??
          'MAT';
      final n = widget.provider.all.where((m) => m.category == _category).length + 1;
      final code = '$prefix-${n.toString().padLeft(3, '0')}';
      widget.provider.addMaterial(StoneMaterial(
        id: 'm${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        code: code,
        category: _category,
        country: _countryCtrl.text.trim().isEmpty ? '—' : _countryCtrl.text.trim(),
        swatchColor: _swatchColor,
        thicknesses: thicknesses,
      ));
    }

    widget.provider.setMatView(MatViewMode.list);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _FormHeader(
            isEdit: _isEdit,
            onBack: () => widget.provider.setMatView(MatViewMode.list),
            onSave: _save,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                _FormSection(
                  title: 'Podstawowe informacje',
                  children: [
                    _FormField(
                      label: 'Nazwa kamienia',
                      child: _StyledTextField(
                        controller: _nameCtrl,
                        placeholder: 'np. Bengal Black',
                      ),
                    ),
                    const SizedBox(height: 16),
                    _FormField(
                      label: 'Kategoria',
                      child: Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: _categories.map((cat) {
                          final active = cat == _category;
                          return GestureDetector(
                            onTap: () => setState(() => _category = cat),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 140),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 9),
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.darkPanel
                                    : AppColors.warmWhite,
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: active
                                      ? AppColors.darkPanel
                                      : AppColors.borderLight,
                                ),
                              ),
                              child: Text(
                                cat,
                                style: AppTextStyles.ibmSans(
                                  size: 13,
                                  weight: FontWeight.w500,
                                  color: active
                                      ? const Color(0xFFF4EFE7)
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _FormField(
                      label: 'Kraj pochodzenia',
                      child: _StyledTextField(
                        controller: _countryCtrl,
                        placeholder: 'np. Indie',
                      ),
                    ),
                    const SizedBox(height: 16),
                    _FormField(
                      label: 'Próbka koloru',
                      child: _SwatchPicker(
                        selected: _swatchColor,
                        onSelect: (c) => setState(() => _swatchColor = c),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _ThicknessSection(
                  rows: _thicknessRows,
                  onAdd: _addThickness,
                  onRemove: _removeThickness,
                  onChanged: () => setState(() {}),
                ),
              ],
            ),
          ),
          _FormBottomBar(
            onCancel: () => widget.provider.setMatView(MatViewMode.list),
            onSave: _save,
          ),
        ],
      ),
    );
  }
}

class _ThicknessRow {
  final TextEditingController cmController;
  final TextEditingController priceController;

  _ThicknessRow({String cm = '', String price = ''})
      : cmController = TextEditingController(text: cm),
        priceController = TextEditingController(text: price);

  void dispose() {
    cmController.dispose();
    priceController.dispose();
  }
}

class _FormHeader extends StatelessWidget {
  const _FormHeader({
    required this.isEdit,
    required this.onBack,
    required this.onSave,
  });

  final bool isEdit;
  final VoidCallback onBack;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardBg,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: const Icon(
                Icons.chevron_left_rounded,
                color: AppColors.textPrimary,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEdit ? 'Materiały / Edycja' : 'Materiały / Nowy',
                  style: AppTextStyles.ibmMono(
                    size: 11,
                    color: const Color(0xFF9B968C),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isEdit ? 'Edycja materiału' : 'Nowy materiał',
                  style: AppTextStyles.spectral(
                    size: 18,
                    weight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              _OutlineButton(
                label: 'Anuluj',
                onTap: onBack,
              ),
              const SizedBox(width: 10),
              _DarkButton(
                label: 'Zapisz',
                onTap: onSave,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: AppTextStyles.ibmMono(
              size: 11,
              letterSpacing: 0.08,
              color: const Color(0xFF9B968C),
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.ibmSans(
            size: 13,
            weight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 7),
        child,
      ],
    );
  }
}

class _StyledTextField extends StatefulWidget {
  const _StyledTextField({
    required this.controller,
    required this.placeholder,
    this.useMono = false,
  });

  final TextEditingController controller;
  final String placeholder;
  final bool useMono;

  @override
  State<_StyledTextField> createState() => _StyledTextFieldState();
}

class _StyledTextFieldState extends State<_StyledTextField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (v) => setState(() => _focused = v),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: AppColors.warmWhite,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _focused ? AppColors.accent : AppColors.borderLight,
          ),
        ),
        child: TextField(
          controller: widget.controller,
          style: widget.useMono
              ? AppTextStyles.ibmMono(size: 14, color: AppColors.textPrimary)
              : AppTextStyles.ibmSans(size: 14, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: widget.placeholder,
            hintStyle: AppTextStyles.ibmSans(
              size: 14,
              color: AppColors.textPlaceholder,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 11,
            ),
          ),
        ),
      ),
    );
  }
}

class _SwatchPicker extends StatelessWidget {
  const _SwatchPicker({required this.selected, required this.onSelect});

  final Color selected;
  final ValueChanged<Color> onSelect;

  static const _presets = [
    Color(0xFF2B2B2E),
    Color(0xFF7C4A40),
    Color(0xFF6E6E72),
    Color(0xFF5A5A60),
    Color(0xFF9A9A93),
    Color(0xFF7A6E74),
    Color(0xFFE4E0D6),
    Color(0xFFC9BBA6),
    Color(0xFFB5A88E),
    Color(0xFF8A7A6A),
    Color(0xFF4A6E5A),
    Color(0xFF6A4E3A),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _presets.map((color) {
        final isSelected = color.value == selected.value;
        return GestureDetector(
          onTap: () => onSelect(color),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected
                    ? AppColors.accent
                    : Colors.black.withOpacity(0.1),
                width: isSelected ? 2.5 : 0.5,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.accent.withOpacity(0.35),
                        blurRadius: 6,
                        spreadRadius: 1,
                      )
                    ]
                  : null,
            ),
            child: isSelected
                ? Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: _contrastColor(color),
                  )
                : null,
          ),
        );
      }).toList(),
    );
  }

  Color _contrastColor(Color bg) {
    final luminance = bg.computeLuminance();
    return luminance > 0.4 ? Colors.black87 : Colors.white;
  }
}

class _ThicknessSection extends StatelessWidget {
  const _ThicknessSection({
    required this.rows,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
  });

  final List<_ThicknessRow> rows;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(22),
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
                      'GRUBOŚCI I CENY',
                      style: AppTextStyles.ibmMono(
                        size: 11,
                        letterSpacing: 0.08,
                        color: const Color(0xFF9B968C),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Podaj cenę za m² dla każdej dostępnej grubości płyty',
                      style: AppTextStyles.ibmSans(
                        size: 12.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: onAdd,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: AppColors.chipBg,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: AppColors.chipBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.add_rounded,
                        size: 14,
                        color: Color(0xFF8A6A2C),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Dodaj grubość',
                        style: AppTextStyles.ibmSans(
                          size: 13,
                          weight: FontWeight.w600,
                          color: const Color(0xFF8A6A2C),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Column headers
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
            child: Row(
              children: [
                SizedBox(
                  width: 110,
                  child: Text(
                    'GRUBOŚĆ (CM)',
                    style: AppTextStyles.ibmMono(
                      size: 10.5,
                      letterSpacing: 0.05,
                      color: const Color(0xFF9B968C),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'CENA ZA M² (ZŁ)',
                    style: AppTextStyles.ibmMono(
                      size: 10.5,
                      letterSpacing: 0.05,
                      color: const Color(0xFF9B968C),
                    ),
                  ),
                ),
                const SizedBox(width: 52),
              ],
            ),
          ),
          Column(
            children: List.generate(rows.length, (i) {
              return Padding(
                padding: EdgeInsets.only(bottom: i < rows.length - 1 ? 10 : 0),
                child: _ThicknessRowWidget(
                  row: rows[i],
                  onRemove: () => onRemove(i),
                  onChanged: onChanged,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _ThicknessRowWidget extends StatelessWidget {
  const _ThicknessRowWidget({
    required this.row,
    required this.onRemove,
    required this.onChanged,
  });

  final _ThicknessRow row;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: _StyledTextField(
            controller: row.cmController,
            placeholder: 'np. 3',
            useMono: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _PriceTextField(
            controller: row.priceController,
            placeholder: 'np. 420',
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: onRemove,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: const Icon(
              Icons.remove_rounded,
              size: 18,
              color: Color(0xFFA8705E),
            ),
          ),
        ),
      ],
    );
  }
}

class _PriceTextField extends StatefulWidget {
  const _PriceTextField({required this.controller, required this.placeholder});

  final TextEditingController controller;
  final String placeholder;

  @override
  State<_PriceTextField> createState() => _PriceTextFieldState();
}

class _PriceTextFieldState extends State<_PriceTextField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (v) => setState(() => _focused = v),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: AppColors.warmWhite,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _focused ? AppColors.accent : AppColors.borderLight,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: widget.controller,
                keyboardType: TextInputType.number,
                style: AppTextStyles.ibmMono(
                  size: 14,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: widget.placeholder,
                  hintStyle: AppTextStyles.ibmSans(
                    size: 14,
                    color: AppColors.textPlaceholder,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 11,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 13),
              child: Text(
                'zł/m²',
                style: AppTextStyles.ibmSans(
                  size: 13,
                  color: AppColors.textPlaceholder,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormBottomBar extends StatelessWidget {
  const _FormBottomBar({required this.onCancel, required this.onSave});

  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardBg,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Row(
        children: [
          Expanded(
            child: _OutlineButton(label: 'Anuluj', onTap: onCancel),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: _DarkButton(label: 'Zapisz materiał', onTap: onSave),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SHARED BUTTON WIDGETS
// ─────────────────────────────────────────────

class _DarkButton extends StatelessWidget {
  const _DarkButton({required this.label, required this.onTap, this.icon});

  final String label;
  final VoidCallback onTap;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.darkPanel,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              icon!,
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: AppTextStyles.ibmSans(
                size: 13,
                weight: FontWeight.w600,
                color: const Color(0xFFF4EFE7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTextStyles.ibmSans(
              size: 14,
              weight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _PlusIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 13,
      height: 13,
      child: CustomPaint(painter: _PlusPainter()),
    );
  }
}

class _PlusPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF4EFE7)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final cx = size.width / 2;
    final cy = size.height / 2;
    canvas.drawLine(Offset(cx, 0), Offset(cx, size.height), paint);
    canvas.drawLine(Offset(0, cy), Offset(size.width, cy), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
