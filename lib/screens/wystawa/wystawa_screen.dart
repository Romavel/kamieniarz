import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../models/monument.dart';
import '../../providers/monuments_provider.dart';
import 'monument_detail_screen.dart';

class WystawaScreen extends StatefulWidget {
  const WystawaScreen({super.key});

  @override
  State<WystawaScreen> createState() => _WystawaScreenState();
}

class _WystawaScreenState extends State<WystawaScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _searchFocused = false;

  static const List<String> _filterChips = [
    'Wszystkie',
    'Pojedynczy',
    'Podwójny',
    'Urnowy',
    'Dziecięcy',
  ];

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() {
      setState(() => _searchFocused = _searchFocus.hasFocus);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  String _formatPrice(int price) {
    final s = price.toString();
    final buffer = StringBuffer();
    final offset = s.length % 3;
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (i - offset) % 3 == 0) buffer.write(' ');
      buffer.write(s[i]);
    }
    return '${buffer.toString()} zł';
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MonumentsProvider>(context);
    final monuments = provider.filtered;
    final total = provider.all.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _Header(
            count: total,
            onAddPressed: () {
              // Placeholder: navigate to add monument screen
            },
          ),
          _SearchBar(
            controller: _searchController,
            focusNode: _searchFocus,
            isFocused: _searchFocused,
            onChanged: (q) => provider.setSearch(q),
          ),
          _FilterChips(
            chips: _filterChips,
            selected: provider.typeFilter,
            onSelect: (t) => provider.setTypeFilter(t),
          ),
          Expanded(
            child: monuments.isEmpty
                ? _EmptyState(isFiltered: provider.searchQuery.isNotEmpty || provider.typeFilter != 'Wszystkie')
                : _MonumentGrid(
                    monuments: monuments,
                    formatPrice: _formatPrice,
                    onTap: (monument) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MonumentDetailScreen(
                            monument: monument,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final int count;
  final VoidCallback onAddPressed;

  const _Header({required this.count, required this.onAddPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cardBg,
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ekspozycja', style: AppTextStyles.screenTitle),
                const SizedBox(height: 2),
                Text(
                  '$count wzorów · ceny ustandaryzowane',
                  style: AppTextStyles.ibmSans(
                    size: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onAddPressed,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.darkPanel,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _PlusIcon(color: AppColors.background, size: 13),
                  const SizedBox(width: 7),
                  Text(
                    'Dodaj',
                    style: AppTextStyles.ibmSans(
                      size: 13,
                      weight: FontWeight.w600,
                      color: AppColors.background,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Search Bar ───────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isFocused;
  final ValueChanged<String> onChanged;

  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.isFocused,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isFocused ? AppColors.accent : AppColors.borderLight,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            const _SearchIcon(),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                onChanged: onChanged,
                style: AppTextStyles.ibmSans(
                  size: 14,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Szukaj nazwy, ID lub kamienia…',
                  hintStyle: AppTextStyles.ibmSans(
                    size: 14,
                    color: AppColors.textPlaceholder,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
        ),
      ),
    );
  }
}

// ─── Filter Chips ─────────────────────────────────────────────────────────────

class _FilterChips extends StatelessWidget {
  final List<String> chips;
  final String selected;
  final ValueChanged<String> onSelect;

  const _FilterChips({
    required this.chips,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final chip = chips[i];
          final active = chip == selected;
          return GestureDetector(
            onTap: () => onSelect(chip),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: active ? AppColors.darkPanel : AppColors.cardBg,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: active ? AppColors.darkPanel : AppColors.borderLight,
                ),
              ),
              child: Text(
                chip,
                style: AppTextStyles.ibmSans(
                  size: 12.5,
                  weight: FontWeight.w500,
                  color: active ? AppColors.background : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Monument Grid ────────────────────────────────────────────────────────────

class _MonumentGrid extends StatelessWidget {
  final List<Monument> monuments;
  final String Function(int) formatPrice;
  final ValueChanged<Monument> onTap;

  const _MonumentGrid({
    required this.monuments,
    required this.formatPrice,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemCount: monuments.length,
      itemBuilder: (_, i) => _MonumentCard(
        monument: monuments[i],
        formatPrice: formatPrice,
        onTap: () => onTap(monuments[i]),
      ),
    );
  }
}

// ─── Monument Card ────────────────────────────────────────────────────────────

class _MonumentCard extends StatelessWidget {
  final Monument monument;
  final String Function(int) formatPrice;
  final VoidCallback onTap;

  const _MonumentCard({
    required this.monument,
    required this.formatPrice,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image area
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: _ImageArea(
                monument: monument,
              ),
            ),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Exhibit ID
                    Text(
                      monument.exhibitId,
                      style: AppTextStyles.ibmMono(
                        size: 10,
                        weight: FontWeight.w500,
                        color: AppColors.textMuted,
                        letterSpacing: 0.04,
                      ),
                    ),
                    const SizedBox(height: 3),
                    // Name
                    Text(
                      monument.name,
                      style: AppTextStyles.spectral(
                        size: 14.5,
                        weight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    // Type chip
                    _TypeChip(type: monument.type),
                    const Spacer(),
                    // Prices
                    Container(
                      padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: AppColors.border, width: 1),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Expo',
                                style: AppTextStyles.ibmMono(
                                  size: 9.5,
                                  color: AppColors.textMuted,
                                  letterSpacing: 0.05,
                                ),
                              ),
                              Text(
                                formatPrice(monument.priceExpo),
                                style: AppTextStyles.spectral(
                                  size: 14.5,
                                  weight: FontWeight.w600,
                                  color: const Color(0xFF7A6A4D),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 1),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Nowy',
                                style: AppTextStyles.ibmMono(
                                  size: 9.5,
                                  color: AppColors.textPlaceholder,
                                ),
                              ),
                              Text(
                                formatPrice(monument.priceNew),
                                style: AppTextStyles.ibmMono(
                                  size: 10.5,
                                  color: AppColors.textPlaceholder,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Image Area ───────────────────────────────────────────────────────────────

class _ImageArea extends StatelessWidget {
  final Monument monument;

  const _ImageArea({required this.monument});

  @override
  Widget build(BuildContext context) {
    if (monument.imageUrl != null) {
      return AspectRatio(
        aspectRatio: 1.1,
        child: Image.network(
          monument.imageUrl!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _Placeholder(exhibitId: monument.exhibitId),
        ),
      );
    }
    return AspectRatio(
      aspectRatio: 1.1,
      child: _Placeholder(exhibitId: monument.exhibitId),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final String exhibitId;

  const _Placeholder({required this.exhibitId});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE7DECE), Color(0xFFF1EADB)],
          stops: [0.0, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Hatching pattern via CustomPaint
          Positioned.fill(
            child: CustomPaint(painter: _HatchPainter()),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF4EFE7).withOpacity(0.85),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Text(
                exhibitId,
                style: AppTextStyles.ibmMono(
                  size: 10,
                  weight: FontWeight.w500,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.04,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HatchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD9CFBF).withOpacity(0.5)
      ..strokeWidth = 1;
    const step = 14.0;
    for (double i = -size.height; i < size.width + size.height; i += step) {
      canvas.drawLine(Offset(i, 0), Offset(i + size.height, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_HatchPainter oldDelegate) => false;
}

// ─── Type Chip ────────────────────────────────────────────────────────────────

class _TypeChip extends StatelessWidget {
  final String type;

  const _TypeChip({required this.type});

  @override
  Widget build(BuildContext context) {
    // Normalise to base type for color lookup
    final baseType = _baseType(type);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.monTypeBg(baseType),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        type,
        style: AppTextStyles.ibmSans(
          size: 10.5,
          weight: FontWeight.w600,
          color: AppColors.monTypeFg(baseType),
        ),
      ),
    );
  }

  String _baseType(String type) {
    if (type.startsWith('Pojedynczy')) return 'Pojedynczy';
    if (type.startsWith('Podwójny')) return 'Podwójny';
    if (type.startsWith('Urnowy')) return 'Urnowy';
    if (type.startsWith('Dziecięcy')) return 'Dziecięcy';
    return type;
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final bool isFiltered;

  const _EmptyState({required this.isFiltered});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 48,
              color: AppColors.textMuted.withOpacity(0.5),
            ),
            const SizedBox(height: 14),
            Text(
              isFiltered
                  ? 'Brak pomników dla podanych kryteriów.'
                  : 'Brak pomników w ekspozycji.',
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

// ─── Small SVG-equivalent icons ───────────────────────────────────────────────

class _PlusIcon extends StatelessWidget {
  final Color color;
  final double size;

  const _PlusIcon({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _PlusIconPainter(color: color),
    );
  }
}

class _PlusIconPainter extends CustomPainter {
  final Color color;

  const _PlusIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final mid = size.width / 2;
    canvas.drawLine(Offset(mid, 1), Offset(mid, size.height - 1), paint);
    canvas.drawLine(Offset(1, mid), Offset(size.width - 1, mid), paint);
  }

  @override
  bool shouldRepaint(_PlusIconPainter old) => old.color != color;
}

class _SearchIcon extends StatelessWidget {
  const _SearchIcon();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(16, 16),
      painter: _SearchIconPainter(),
    );
  }
}

class _SearchIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textPlaceholder
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(const Offset(7, 7), 4.5, paint);
    canvas.drawLine(const Offset(10.5, 10.5), const Offset(14.5, 14.5), paint);
  }

  @override
  bool shouldRepaint(_SearchIconPainter old) => false;
}
