import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/widgets/form-dialog.dart';
import 'package:pos/features/brand/data/model/brand.dart';
import 'package:pos/features/brand/presentation/provider/brand-provider.dart';
import 'package:pos/features/brand/presentation/widget/brand-card.dart';
import 'package:pos/features/brand/presentation/widget/brand-form.dart';
import 'package:pos/localization/brand-local.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:pos/utils/responsive.dart';

class BrandPage extends ConsumerStatefulWidget {
  const BrandPage({super.key});

  @override
  ConsumerState<BrandPage> createState() => _BrandPageState();
}

class _BrandPageState extends ConsumerState<BrandPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openBrandForm([Brand? brand]) {
    showAppFormDialog<void>(
      context: context,
      title: brand == null
          ? BrandScreenLocale.brandAddTitle.getString(context)
          : BrandScreenLocale.brandEditTitle.getString(context),
      description: BrandScreenLocale.brandFormDescription.getString(context),
      child: BrandForm(
        brand: brand,
        onCancel: () => Navigator.of(context).pop(),
        onClear: () => Navigator.of(context).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final brands = ref
        .watch(brandProvider)
        .maybeWhen(data: (items) => items, orElse: () => const <Brand>[]);
    final filteredBrands = brands
        .where(
          (brand) =>
              brand.name.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();

    return Scaffold(
      backgroundColor: isDark ? kBgDark : kBgLight,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(brandProvider),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              BrandScreenLocale.brandEyebrow.getString(context),
                              style: TextStyle(
                                color: isDark
                                    ? kTextSubDark
                                    : const Color(0xFF9AA494),
                                fontSize: 8,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              BrandScreenLocale.brandHeroTitle.getString(
                                context,
                              ),
                              style: TextStyle(
                                color: isDark ? kTextDark : kHomeInk,
                                fontSize: Responsive.font(
                                  context,
                                  mobile: 28,
                                  tablet: 34,
                                  desktop: 40,
                                ),
                                height: 1.08,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -1.2,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              BrandScreenLocale.brandDescription.getString(
                                context,
                              ),
                              style: TextStyle(
                                color: isDark
                                    ? kTextSubDark
                                    : const Color(0xFF9AA494),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: _openBrandForm,
                        icon: const Icon(Icons.add, size: 16),
                        label: Text(
                          BrandScreenLocale.brandAdd.getString(context),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: kHomeGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                sliver: SliverToBoxAdapter(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    style: TextStyle(
                      color: isDark ? kTextDark : kHomeInk,
                      fontSize: 12,
                    ),
                    decoration: InputDecoration(
                      hintText: BrandScreenLocale.brandSearchPlaceholder
                          .getString(context),
                      hintStyle: TextStyle(
                        color: isDark ? kTextSubDark : const Color(0xFFA0AC9A),
                        fontSize: 12,
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF9AAE8E),
                        size: 20,
                      ),
                      filled: true,
                      fillColor: isDark
                          ? Colors.white.withOpacity(.04)
                          : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: isDark
                              ? Colors.white12
                              : const Color(0xFFE3EBDD),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: isDark
                              ? Colors.white12
                              : const Color(0xFFE3EBDD),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: kHomeGreen),
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    filteredBrands.length.toString() +
                        ' ' +
                        BrandScreenLocale.brandCollection.getString(context),
                    style: TextStyle(
                      color: isDark ? kTextSubDark : const Color(0xFFA0AC9A),
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                sliver: BrandCard(
                  brands: filteredBrands,
                  onAdd: _openBrandForm,
                  onEdit: _openBrandForm,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
