import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../models/monument.dart';

class MonumentDetailScreen extends StatelessWidget {
  final Monument monument;

  const MonumentDetailScreen({super.key, required this.monument});

  String _formatPrice(int price) {
    final s = price.toString();
    final buffer = StringBuffer();
    final offset = s.length % 3;
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (i - offset) % 3 == 0) buffer.write(' ');
      buffer.write(s[i]);
    }
    return '${buffer.toString()} zł';
  }

  String _baseType(String type) {
    if (type.startsWith('Pojedynczy')) return 'Pojedynczy';
    if (type.startsWith('Podwójny')) return 'Podwójny';
    if (type.startsWith('Urnowy')) return 'Urnowy';
    if (type.startsWith('Dziecięcy')) return 'Dziecięcy';
    return type;
  }

  @override
  Widget build(BuildContext context) {
    final savings = monument.priceNew - monument.priceExpo;
    final baseType = _baseType(monument.type);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Header bar
          Container(
            color: AppColors.cardBg,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              left: 16,
              right: 16,
              bottom: 12,
            ),
            child: Row(
              children: [
                // Back button
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: const Center(child: _BackChevron()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Wystawa / ${monument.exhibitId}',
                        style: AppTextStyles.ibmMono(
                          size: 10.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        monument.name,
                        style: AppTextStyles.spectral(
                          size: 17,
                          weight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Large image / placeholder
                  _LargeImageArea(monument: monument),
                  const SizedBox(height: 16),

                  // Name and meta
                  Text(
                    monument.name,
                    style: AppTextStyles.spectral(
                      size: 22,
                      weight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      _TypeChip(type: monument.type, baseType: baseType),
                      const SizedBox(width: 8),
                      Text(
                        'materiał: ${monument.mainMaterial}',
                        style: AppTextStyles.ibmMono(
                          size: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Price cards
                  _PriceCardNew(priceNew: _formatPrice(monument.priceNew)),
                  const SizedBox(height: 11),
                  _PriceCardExpo(
                    priceExpo: _formatPrice(monument.priceExpo),
                    savings: savings > 0 ? '−${_formatPrice(savings)}' : null,
                  ),
                  const SizedBox(height: 14),

                  // CTA button
                  _CreateQuoteButton(
                    onPressed: () {
                      // Placeholder: navigate to new quote screen
                    },
                  ),
                  const SizedBox(height: 22),

                  // Elements / Skład section
                  if (monument.elements.isNotEmpty) ...[
                    Text(
                      'SKŁAD',
                      style: AppTextStyles.ibmMono(
                        size: 10.5,
                        color: AppColors.textMuted,
                        letterSpacing: 0.08,
                      ),
                    ),
                    const SizedBox(height: 9),
                    _ElementsList(elements: monument.elements),
                    const SizedBox(height: 22),
                  ],

                  // Specification grid
                  Text(
                    'SPECYFIKACJA',
                    style: AppTextStyles.ibmMono(
                      size: 10.5,
                      color: AppColors.textMuted,
                      letterSpacing: 0.08,
                    ),
                  ),
                  const SizedBox(height: 9),
                  _SpecGrid(
                    type: monument.type,
                    mainMaterial: monument.mainMaterial,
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

// ─── Large Image Area ─────────────────────────────────────────────────────────

class _LargeImageArea extends StatelessWidget {
  final Monument monument;

  const _LargeImageArea({required this.monument});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: monument.imageUrl != null
            ? Image.network(
                monument.imageUrl!,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (_, __, ___) => _LargePlaceholder(exhibitId: monument.exhibitId),
              )
            : _LargePlaceholder(exhibitId: monument.exhibitId),
      ),
    );
  }
}

class _LargePlaceholder extends StatelessWidget {
  final String exhibitId;

  const _LargePlaceholder({required this.exhibitId});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE7DECE), Color(0xFFF1EADB)],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _HatchPainter()),
          ),
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5EDE3),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: Color(0xFF5E9A56),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Na wystawie',
                      style: AppTextStyles.ibmSans(
                        size: 11,
                        weight: FontWeight.w600,
                        color: const Color(0xFF3F6B3C),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFFCFAF6).withOpacity(0.7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'zdjęcie pomnika · $exhibitId',
                style: AppTextStyles.ibmMono(
                  size: 11,
                  color: const Color(0xFFA99E86),
                  letterSpacing: 0.06,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Price Cards ──────────────────────────────────────────────────────────────

class _PriceCardNew extends StatelessWidget {
  final String priceNew;

  const _PriceCardNew({required this.priceNew});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF7F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Cena nowego\nw tym szablonie',
            style: AppTextStyles.ibmMono(
              size: 10,
              color: AppColors.textMuted,
              letterSpacing: 0.05,
            ),
          ),
          Text(
            priceNew,
            style: AppTextStyles.spectral(
              size: 24,
              weight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceCardExpo extends StatelessWidget {
  final String priceExpo;
  final String? savings;

  const _PriceCardExpo({required this.priceExpo, this.savings});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.darkPanel,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CENA Z WYSTAWY',
                style: AppTextStyles.ibmMono(
                  size: 10,
                  color: AppColors.accentLight,
                  letterSpacing: 0.05,
                ),
              ),
              if (savings != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5E9A56).withOpacity(0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$savings taniej',
                    style: AppTextStyles.ibmSans(
                      size: 11,
                      weight: FontWeight.w600,
                      color: const Color(0xFF9FC79A),
                    ),
                  ),
                ),
              ],
            ],
          ),
          Text(
            priceExpo,
            style: AppTextStyles.spectral(
              size: 24,
              weight: FontWeight.w600,
              color: AppColors.background,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── CTA Button ───────────────────────────────────────────────────────────────

class _CreateQuoteButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _CreateQuoteButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomPaint(
              size: const Size(14, 14),
              painter: _PlusIconPainter(color: const Color(0xFF211F1C)),
            ),
            const SizedBox(width: 8),
            Text(
              'Stwórz wycenę z tego wzoru',
              style: AppTextStyles.ibmSans(
                size: 14.5,
                weight: FontWeight.w600,
                color: const Color(0xFF211F1C),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Elements List ────────────────────────────────────────────────────────────

class _ElementsList extends StatelessWidget {
  final List<MonumentElement> elements;

  const _ElementsList({required this.elements});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: List.generate(elements.length, (i) {
          final element = elements[i];
          final isLast = i == elements.length - 1;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              border: isLast
                  ? null
                  : const Border(
                      bottom: BorderSide(color: Color(0xFFF1EBE0), width: 1),
                    ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  element.elementName,
                  style: AppTextStyles.ibmSans(
                    size: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  element.material,
                  style: AppTextStyles.ibmSans(
                    size: 13,
                    weight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

// ─── Spec Grid ────────────────────────────────────────────────────────────────

class _SpecGrid extends StatelessWidget {
  final String type;
  final String mainMaterial;

  const _SpecGrid({required this.type, required this.mainMaterial});

  Widget _specCell(String label, String value, {bool rightMargin = false}) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.only(right: rightMargin ? 10 : 0),
        padding: const EdgeInsets.fromLTRB(13, 11, 13, 13),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.ibmSans(
                size: 10.5,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: AppTextStyles.ibmSans(
                size: 13,
                weight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _specCell('Typ', type, rightMargin: true),
        _specCell('Materiał główny', mainMaterial),
      ],
    );
  }
}

// ─── Type Chip ────────────────────────────────────────────────────────────────

class _TypeChip extends StatelessWidget {
  final String type;
  final String baseType;

  const _TypeChip({required this.type, required this.baseType});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.monTypeBg(baseType),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        type,
        style: AppTextStyles.ibmSans(
          size: 11.5,
          weight: FontWeight.w600,
          color: AppColors.monTypeFg(baseType),
        ),
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

class _BackChevron extends StatelessWidget {
  const _BackChevron();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(15, 15),
      painter: _BackChevronPainter(),
    );
  }
}

class _BackChevronPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textPrimary
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.65, size.height * 0.1)
      ..lineTo(size.width * 0.25, size.height * 0.5)
      ..lineTo(size.width * 0.65, size.height * 0.9);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BackChevronPainter old) => false;
}

class _HatchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD9CFBF).withOpacity(0.4)
      ..strokeWidth = 1;
    const step = 16.0;
    for (double i = -size.height; i < size.width + size.height; i += step) {
      canvas.drawLine(Offset(i, 0), Offset(i + size.height, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_HatchPainter old) => false;
}

class _PlusIconPainter extends CustomPainter {
  final Color color;

  const _PlusIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final mid = size.width / 2;
    canvas.drawLine(Offset(mid, 1.5), Offset(mid, size.height - 1.5), paint);
    canvas.drawLine(Offset(1.5, mid), Offset(size.width - 1.5, mid), paint);
  }

  @override
  bool shouldRepaint(_PlusIconPainter old) => old.color != color;
}
