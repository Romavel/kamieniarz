import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../models/quote.dart';
import '../../providers/quotes_provider.dart';

class WycenyScreen extends StatefulWidget {
  const WycenyScreen({super.key});

  @override
  State<WycenyScreen> createState() => _WycenyScreenState();
}

class _WycenyScreenState extends State<WycenyScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _searchFocused = false;

  static const List<String> _categories = [
    'Wszystkie',
    'Nagrobek',
    'Blaty',
    'Parapety',
    'Inne',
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

  String _formatValue(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buf.write(' ');
      buf.write(s[i]);
      count++;
    }
    return '${buf.toString().split('').reversed.join()} zł';
  }

  void _showQuoteDetail(BuildContext context, Quote quote) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _QuoteDetailSheet(
        quote: quote,
        formatValue: _formatValue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QuotesProvider>(
      builder: (context, provider, _) {
        final quotes = provider.filtered;
        return Scaffold(
          backgroundColor: AppColors.background,
          floatingActionButton: _NewQuoteFab(),
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    _buildStatsBand(provider),
                    _buildSearchField(provider),
                    _buildCategoryChips(provider),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 2, 18, 32),
                sliver: quotes.isEmpty
                    ? SliverToBoxAdapter(child: _buildEmptyState())
                    : SliverList.separated(
                        itemCount: quotes.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, i) => _QuoteCard(
                          quote: quotes[i],
                          formatValue: _formatValue,
                          onTap: () => _showQuoteDetail(context, quotes[i]),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 2),
      child: Text(
        'Wyceny',
        style: AppTextStyles.screenTitle,
      ),
    );
  }

  Widget _buildStatsBand(QuotesProvider provider) {
    final pct = provider.acceptedPercent.round();
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 4, 18, 12),
      decoration: BoxDecoration(
        color: AppColors.darkPanel,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF28261F).withOpacity(0.28),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _StatCell(
                    label: 'W CZERWCU',
                    value: provider.totalThisMonth.toString(),
                    borderRight: true,
                    borderBottom: true,
                  ),
                ),
                Expanded(
                  child: _StatCell(
                    label: 'ZAAKCEPT.',
                    value: provider.acceptedThisMonth.toString(),
                    suffix: '$pct%',
                    suffixColor: const Color(0xFF9FC79A),
                    borderBottom: true,
                  ),
                ),
              ],
            ),
          ),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _StatCell(
                    label: 'ŚREDNIA',
                    value: _formatValue(provider.avgValue),
                    valueSizeLarge: false,
                    borderRight: true,
                  ),
                ),
                Expanded(
                  child: _StatCell(
                    label: 'OCZEKUJE',
                    value: provider.pendingCount.toString(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(QuotesProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color:
                _searchFocused ? AppColors.accent : AppColors.borderLight,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 12),
              child: Icon(
                Icons.search_rounded,
                size: 18,
                color: AppColors.textPlaceholder,
              ),
            ),
            Expanded(
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocus,
                style: AppTextStyles.ibmSans(
                  size: 14,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Szukaj klienta lub numeru…',
                  hintStyle: AppTextStyles.ibmSans(
                    size: 14,
                    color: AppColors.textPlaceholder,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 11,
                  ),
                  isDense: true,
                ),
                onChanged: provider.setSearch,
              ),
            ),
            if (_searchController.text.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _searchController.clear();
                  provider.setSearch('');
                },
                child: const Padding(
                  padding: EdgeInsets.only(right: 10),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChips(QuotesProvider provider) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final cat = _categories[i];
          final selected = provider.categoryFilter == cat;
          return GestureDetector(
            onTap: () => provider.setCategory(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.darkPanel
                    : AppColors.cardBg,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: selected
                      ? AppColors.darkPanel
                      : AppColors.borderLight,
                  width: 1,
                ),
              ),
              child: Text(
                cat,
                style: AppTextStyles.ibmSans(
                  size: 12.5,
                  weight: FontWeight.w500,
                  color: selected
                      ? AppColors.background
                      : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 40,
              color: AppColors.textMuted.withOpacity(0.5),
            ),
            const SizedBox(height: 12),
            Text(
              'Brak wyników',
              style: AppTextStyles.ibmSans(
                size: 15,
                weight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Spróbuj innej frazy lub kategorii',
              style: AppTextStyles.ibmSans(
                size: 13,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Stat Cell ────────────────────────────────────────────────────────────────

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    this.suffix,
    this.suffixColor,
    this.valueSizeLarge = true,
    this.borderRight = false,
    this.borderBottom = false,
  });

  final String label;
  final String value;
  final String? suffix;
  final Color? suffixColor;
  final bool valueSizeLarge;
  final bool borderRight;
  final bool borderBottom;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        border: Border(
          right: borderRight
              ? const BorderSide(color: AppColors.darkBorder, width: 1)
              : BorderSide.none,
          bottom: borderBottom
              ? const BorderSide(color: AppColors.darkBorder, width: 1)
              : BorderSide.none,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.statLabel,
          ),
          const SizedBox(height: 7),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: valueSizeLarge
                      ? AppTextStyles.statNumber
                      : AppTextStyles.statNumberMd,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (suffix != null) ...[
                const SizedBox(width: 7),
                Text(
                  suffix!,
                  style: AppTextStyles.ibmSans(
                    size: 11,
                    color: suffixColor ?? AppColors.accentLight,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ── Quote Card ────────────────────────────────────────────────────────────────

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({
    required this.quote,
    required this.formatValue,
    required this.onTap,
  });

  final Quote quote;
  final String Function(int) formatValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quote.client,
                        style: AppTextStyles.cardTitle,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${quote.id} · ${quote.date}',
                        style: AppTextStyles.codeSmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  formatValue(quote.value),
                  style: AppTextStyles.priceLarge,
                ),
              ],
            ),
            const SizedBox(height: 11),
            Row(
              children: [
                _CategoryChip(category: quote.category),
                const SizedBox(width: 8),
                _StatusChip(status: quote.status),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Category Chip ─────────────────────────────────────────────────────────────

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.catBg(category),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        category,
        style: AppTextStyles.ibmSans(
          size: 11.5,
          weight: FontWeight.w600,
          color: AppColors.catFg(category),
        ),
      ),
    );
  }
}

// ── Status Chip ───────────────────────────────────────────────────────────────

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.statusBg(status),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.statusDot(status),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            status,
            style: AppTextStyles.ibmSans(
              size: 11.5,
              weight: FontWeight.w600,
              color: AppColors.statusFg(status),
            ),
          ),
        ],
      ),
    );
  }
}

// ── FAB ───────────────────────────────────────────────────────────────────────

class _NewQuoteFab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        // Navigate to new quote screen
      },
      backgroundColor: AppColors.accent,
      foregroundColor: AppColors.warmWhite,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.add_rounded, size: 26),
    );
  }
}

// ── Quote Detail Bottom Sheet ─────────────────────────────────────────────────

class _QuoteDetailSheet extends StatelessWidget {
  const _QuoteDetailSheet({
    required this.quote,
    required this.formatValue,
  });

  final Quote quote;
  final String Function(int) formatValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10, bottom: 4),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    quote.client,
                    style: AppTextStyles.spectral(
                      size: 20,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
                _StatusChip(status: quote.status),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Text(
              quote.id,
              style: AppTextStyles.codeSmall,
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Divider(color: AppColors.border, height: 1),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              children: [
                _DetailRow(
                  label: 'Data',
                  value: quote.date,
                ),
                const SizedBox(height: 10),
                _DetailRow(
                  label: 'Kategoria',
                  valueWidget: _CategoryChip(category: quote.category),
                ),
                const SizedBox(height: 10),
                _DetailRow(
                  label: 'Wartość',
                  value: formatValue(quote.value),
                  valueStyle: AppTextStyles.spectral(
                    size: 17,
                    weight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              20 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: SizedBox(
              height: 48,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.darkPanel,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Zamknij',
                  style: AppTextStyles.ibmSans(
                    size: 14,
                    weight: FontWeight.w600,
                    color: AppColors.background,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    this.value,
    this.valueStyle,
    this.valueWidget,
  }) : assert(value != null || valueWidget != null);

  final String label;
  final String? value;
  final TextStyle? valueStyle;
  final Widget? valueWidget;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.ibmSans(
            size: 13,
            color: AppColors.textMuted,
          ),
        ),
        valueWidget ??
            Text(
              value!,
              style: valueStyle ??
                  AppTextStyles.ibmSans(
                    size: 13,
                    weight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
            ),
      ],
    );
  }
}
