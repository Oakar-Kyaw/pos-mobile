import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pos/localization/product-local.dart';
import 'package:pos/localization/drawer-local.dart';
import 'package:pos/utils/route-constant.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:pos/utils/font-size.dart';
import 'package:pos/utils/responsive.dart';

class BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  const BottomNavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          splashColor: kPrimary.withOpacity(0.12),
          highlightColor: kPrimary.withOpacity(0.06),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 21,
                  color: selected ? kPrimary : kTextSubLight,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: FontSizeConfig.body4(context),
                    fontWeight: FontWeight.w600,
                    color: selected ? kPrimary : kTextSubLight,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppBottomNavigation extends StatefulWidget {
  const AppBottomNavigation({super.key, required this.router});

  final GoRouter router;

  @override
  State<AppBottomNavigation> createState() => _AppBottomNavigationState();
}

class _AppBottomNavigationState extends State<AppBottomNavigation> {
  @override
  void initState() {
    super.initState();
    widget.router.routerDelegate.addListener(_routeChanged);
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_routeChanged);
    super.dispose();
  }

  void _routeChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final router = widget.router;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final muted = dark ? Colors.white54 : const Color(0xFFB1BCA5);
    final currentPath = router.routerDelegate.currentConfiguration.uri.path;
    final homeSelected = currentPath == AppRoute.home;
    final productsSelected = currentPath == AppRoute.productList;
    final vouchersSelected = currentPath == AppRoute.vouchers;
    final moreSelected = !homeSelected && !productsSelected && !vouchersSelected;
    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF27272A) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(dark ? .25 : .06),
              blurRadius: 14,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                _AppNavItem(
                  icon: Icons.grid_view_rounded,
                  label: ProductScreenLocale.navHome.getString(context),
                  color: homeSelected ? kPrimary : muted,
                  onTap: () => router.go(AppRoute.home),
                ),
                _AppNavItem(
                  icon: LucideIcons.box,
                  label: ProductScreenLocale.navProducts.getString(context),
                  color: productsSelected ? kPrimary : muted,
                  onTap: () => router.go(AppRoute.productList),
                ),
                Expanded(
                  child: Center(
                    child: FloatingActionButton.small(
                      onPressed: () => router.go(AppRoute.home),
                      backgroundColor: kPrimary,
                      foregroundColor: Colors.white,
                      child: const Icon(Icons.add, size: 24),
                    ),
                  ),
                ),
                _AppNavItem(
                  icon: Icons.receipt_long_outlined,
                  label: ProductScreenLocale.navInvoices.getString(context),
                  color: vouchersSelected ? kPrimary : muted,
                  onTap: () => router.push(AppRoute.vouchers),
                ),
                _AppNavItem(
                  icon: Icons.more_horiz,
                  label: ProductScreenLocale.navMore.getString(context),
                  color: moreSelected ? kPrimary : muted,
                  onTap: () => _showMoreSheet(router),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _showMoreSheet(GoRouter router) {
  final navigatorContext = router.routerDelegate.navigatorKey.currentContext;
  if (navigatorContext == null) return;

  showModalBottomSheet<void>(
    context: navigatorContext,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _MoreSheet(router: router),
  );
}

class _MoreSheet extends StatelessWidget {
  const _MoreSheet({required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = dark ? kSurfaceDark : const Color(0xFFFFFEFA);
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
      color: surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ProductScreenLocale.moreTitle.getString(context),
                      style: TextStyle(
                        color: dark ? kTextDark : kHomeInk,
                        fontSize: Responsive.font(
                          context,
                          mobile: 23,
                          tablet: 25,
                          desktop: 27,
                        ),
                        fontWeight: FontWeight.w700,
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
                (item) => InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    router.push(item.$3);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFE8EDE1)),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: muted.withOpacity(.12),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(item.$1, color: muted, size: 28),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Text(
                            item.$2.getString(context),
                            style: TextStyle(
                              color: dark ? kTextDark : kHomeInk,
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
                        Icon(Icons.arrow_forward, color: muted, size: 23),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppNavItem extends StatelessWidget {
  const _AppNavItem({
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}
