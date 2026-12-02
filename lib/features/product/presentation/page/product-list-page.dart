import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pos/api/product.api.dart';
import 'package:pos/core/utils/categories-select.dart';
import 'package:pos/core/utils/brand-select.dart';
import 'package:pos/features/product/presentation/page/product-lists.dart';
import 'package:pos/features/product/presentation/widget/product-form.dart';
import 'package:pos/riverpod/selected-user.riverpod.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:pos/utils/route-constant.dart';
import 'package:pos/utils/responsive.dart';
import 'package:pos/localization/product-local.dart';
import 'package:pos/localization/drawer-local.dart';

class ProductListsPage extends ConsumerStatefulWidget {
  const ProductListsPage({super.key});
  @override
  ConsumerState<ProductListsPage> createState() => _ProductListsPageState();
}

class _ProductListsPageState extends ConsumerState<ProductListsPage> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  String searchQuery = '';
  int? selectedCategoryId;
  int? selectedBrandId;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => searchQuery = value.trim());
    });
  }

  void _showAddProductDialog() {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: ProductScreenLocale.addProduct.getString(context),
      barrierColor: Colors.black.withOpacity(.18),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: const Center(child: _AddProductDialog()),
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: .96, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final products = ref
        .watch(productProvider)
        .maybeWhen(data: (items) => items, orElse: () => const []);
    final lowStock = products
        .where((p) => (p.minStock ?? 0) > 0 && p.stock <= (p.minStock ?? 0))
        .length;

    return PopScope(
      onPopInvokedWithResult: (didPop, __) {
        if (!didPop) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ref.read(selectedDataStateProvider.notifier).clear();
          }
        });
      },
      child: Scaffold(
        backgroundColor: isDark ? kBgDark : kBgLight,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: Column(
                  children: [
                    SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                      child: Column(
                        children: [
                          _Intro(
                            count: products.length,
                            lowStock: lowStock,
                            dark: isDark,
                            onAdd: _showAddProductDialog,
                            onLowStock: () => context.push(AppRoute.lowStock),
                          ),
                          const SizedBox(height: 8),
                          _Toolbar(
                            controller: _searchController,
                            onChanged: _onSearchChanged,
                            onCategoryChanged: (value) {
                              setState(() {
                                selectedCategoryId = int.tryParse(value ?? '');
                              });
                            },
                            onBrandChanged: (value) {
                              setState(() {
                                selectedBrandId = int.tryParse(value ?? '');
                              });
                            },
                            dark: isDark,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ProductLists(
                        searchQuery: searchQuery,
                        categoryId: selectedCategoryId,
                        brandId: selectedBrandId,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({
    required this.count,
    required this.lowStock,
    required this.dark,
    required this.onAdd,
    required this.onLowStock,
  });
  final int count;
  final int lowStock;
  final bool dark;
  final VoidCallback onAdd;
  final VoidCallback onLowStock;

  @override
  Widget build(BuildContext context) {
    final ink = dark ? kTextDark : kHomeInk;
    final sub = dark ? kTextSubDark : const Color(0xFF9AA494);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 18, height: 3, color: kHomeGreen),
            const SizedBox(width: 8),
            Text(
              ProductScreenLocale.organized.getString(context),
              style: TextStyle(
                color: sub,
                fontSize: 8,
                letterSpacing: 2.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                ProductScreenLocale.heroTitle.getString(context),
                style: TextStyle(
                  color: ink,
                  fontSize: Responsive.font(
                    context,
                    mobile: 16,
                    tablet: 25,
                    desktop: 27,
                  ),
                  height: 1.08,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.1,
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 17),
              label: Text(ProductScreenLocale.addProduct.getString(context)),
              style: FilledButton.styleFrom(
                backgroundColor: kHomeGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          ProductScreenLocale.productDescription.getString(context),
          style: TextStyle(color: sub, fontSize: 10),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(LucideIcons.box, size: 18, color: sub),
            const SizedBox(width: 10),
            Text(
              '$count',
              style: TextStyle(
                color: ink,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              ProductScreenLocale.totalProducts.getString(context),
              style: TextStyle(color: sub, fontSize: 11),
            ),
            const Spacer(),
            InkWell(
              onTap: onLowStock,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    const Icon(Icons.circle, size: 7, color: Color(0xFFD1B171)),
                    const SizedBox(width: 9),
                    Text(
                      '$lowStock',
                      style: TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      ProductScreenLocale.lowStockLabel.getString(context),
                      style: TextStyle(color: sub, fontSize: 11),
                    ),
                    const SizedBox(width: 10),
                    Icon(Icons.arrow_forward, size: 17, color: sub),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AddProductDialog extends StatelessWidget {
  const _AddProductDialog();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? kSurfaceDark : const Color(0xFFFFFEFA);
    final ink = isDark ? kTextDark : kHomeInk;
    final sub = isDark ? kTextSubDark : const Color(0xFFA0AE98);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 760),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.18),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 12, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ProductScreenLocale.organized.getString(context),
                            style: TextStyle(
                              color: sub,
                              fontSize: 8,
                              letterSpacing: 1.8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            ProductScreenLocale.addProduct.getString(context),
                            style: TextStyle(
                              color: ink,
                              fontSize: Responsive.font(
                                context,
                                mobile: 23,
                                tablet: 25,
                                desktop: 27,
                              ),
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.8,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            ProductScreenLocale.addProductSubtitle.getString(
                              context,
                            ),
                            style: TextStyle(color: sub, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close, color: sub),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                indent: 24,
                endIndent: 24,
                color: isDark ? Colors.white12 : const Color(0xFFE8EDE1),
              ),
              const Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(14, 16, 14, 24),
                  child: ProductForm(dialogStyle: true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.controller,
    required this.onChanged,
    required this.onCategoryChanged,
    required this.onBrandChanged,
    required this.dark,
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onBrandChanged;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final border = dark ? Colors.white12 : const Color(0xFFE0E7D8);
    final surface = dark ? kSurfaceDark : Colors.white;
    final sub = dark ? kTextSubDark : const Color(0xFF82917D);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          TextField(
            controller: controller,
            onChanged: onChanged,
            style: TextStyle(color: dark ? kTextDark : kHomeInk, fontSize: 11),
            decoration: InputDecoration(
              hintText: ProductScreenLocale.searchPlaceholder.getString(
                context,
              ),
              hintStyle: TextStyle(color: sub, fontSize: 11),
              prefixIcon: Icon(Icons.search, color: sub, size: 19),
              filled: true,
              fillColor: dark
                  ? Colors.white.withOpacity(.04)
                  : const Color(0xFFFAFBF7),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(color: border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: kHomeGreen),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: dark
                        ? Colors.white.withOpacity(.05)
                        : const Color(0xFFF5F8F0),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.tune, size: 18, color: sub),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DefaultTextStyle(
                          style: TextStyle(color: sub, fontSize: 10),
                          child: CategoriesSelect(
                            allCategories: true,
                            borderless: true,
                            onChanged: onCategoryChanged,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: dark
                        ? Colors.white.withOpacity(.05)
                        : const Color(0xFFF5F8F0),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.sell_outlined, size: 18, color: sub),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DefaultTextStyle(
                          style: TextStyle(color: sub, fontSize: 10),
                          child: BrandSelect(
                            allBrands: true,
                            noSelect: false,
                            borderless: true,
                            onChanged: onBrandChanged,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({
    required this.icon,
    required this.label,
    required this.dark,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool dark;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final border = dark ? Colors.white12 : const Color(0xFFE0E7D8);
    final sub = dark ? kTextSubDark : const Color(0xFF82917D);
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18, color: sub),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (label.startsWith('All')) ...[
            const SizedBox(width: 8),
            const Icon(Icons.keyboard_arrow_down, size: 18),
          ],
        ],
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: sub,
        alignment: Alignment.centerLeft,
        side: BorderSide(color: border),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        textStyle: const TextStyle(fontSize: 11),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.dark, required this.onAdd});
  final bool dark;
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) {
    final muted = dark ? kTextSubDark : const Color(0xFFB1BCA5);
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 9, 18, 12),
        decoration: BoxDecoration(
          color: dark ? kSurfaceDark : Colors.white,
          border: Border(
            top: BorderSide(
              color: dark ? Colors.white12 : const Color(0xFFE9EEE5),
            ),
          ),
        ),
        child: Row(
          children: [
            _NavItem(
              icon: Icons.grid_view_rounded,
              label: ProductScreenLocale.navHome.getString(context),
              color: muted,
              onTap: () => context.go(AppRoute.home),
            ),
            _NavItem(
              icon: LucideIcons.box,
              label: ProductScreenLocale.navProducts.getString(context),
              color: kHomeGreen,
              selected: true,
              onTap: () {},
            ),
            Expanded(
              child: Center(
                child: FloatingActionButton.small(
                  onPressed: () => context.go(AppRoute.home),
                  backgroundColor: kHomeGreen,
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.add, size: 25),
                ),
              ),
            ),
            _NavItem(
              icon: Icons.receipt_long_outlined,
              label: ProductScreenLocale.navInvoices.getString(context),
              color: muted,
              onTap: () {},
            ),
            _NavItem(
              icon: Icons.more_horiz,
              label: ProductScreenLocale.navMore.getString(context),
              color: muted,
              onTap: () => _showMoreSheet(context),
            ),
          ],
        ),
      ),
    );
  }
}

void _showMoreSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => const _MoreSheet(),
  );
}

class _MoreSheet extends StatelessWidget {
  const _MoreSheet();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = dark ? kSurfaceDark : const Color(0xFFFFFEFA);
    final ink = dark ? kTextDark : kHomeInk;
    final muted = dark ? kTextSubDark : const Color(0xFF8EA184);
    final items = [
      (LucideIcons.tag, DrawerScreenLocale.drawerBrand, AppRoute.brand),
      (
        LucideIcons.chartNoAxesColumn,
        DrawerScreenLocale.drawerSaleReport,
        AppRoute.saleReports,
      ),
      (
        LucideIcons.walletCards,
        DrawerScreenLocale.drawerExpense,
        AppRoute.generalExpense,
      ),
      (
        LucideIcons.landmark,
        DrawerScreenLocale.drawerBankAccount,
        AppRoute.account,
      ),
      (
        LucideIcons.bell,
        DrawerScreenLocale.drawerNotification,
        AppRoute.notification,
      ),
      (LucideIcons.settings2, ProductScreenLocale.settings, AppRoute.profile),
    ];

    return Material(
      color: Colors.transparent,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.18),
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ProductScreenLocale.moreTitle.getString(context),
                      style: TextStyle(
                        color: ink,
                        fontSize: Responsive.font(
                          context,
                          mobile: 14,
                          tablet: 25,
                          desktop: 27,
                        ),
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.8,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: muted, size: 28),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ...items.map(
                (item) => _MoreSheetItem(
                  icon: item.$1,
                  label: item.$2.getString(context),
                  color: muted,
                  onTap: () {
                    Navigator.pop(context);
                    context.push(item.$3);
                  },
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.help_outline, color: muted, size: 22),
                  const SizedBox(width: 10),
                  Text(
                    ProductScreenLocale.needHelp.getString(context),
                    style: TextStyle(
                      color: muted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoreSheetItem extends StatelessWidget {
  const _MoreSheetItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE8EDE1))),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: color.withOpacity(.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: color == kHomeGreen ? kHomeInk : kHomeInk,
                fontSize: Responsive.font(
                  context,
                  mobile: 14,
                  tablet: 15,
                  desktop: 16,
                ),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Icon(Icons.arrow_forward, color: color, size: 23),
        ],
      ),
    ),
  );
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.selected = false,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool selected;
  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 21, color: color),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}
