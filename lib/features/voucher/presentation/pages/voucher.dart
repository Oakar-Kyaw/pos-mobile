import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pos/core/utils/date-range-select.dart';
import 'package:pos/core/utils/user-select.dart';
import 'package:pos/features/voucher/data/model/voucher-detail.dart';
import 'package:pos/features/voucher/presentation/pages/voucher-list.dart';
import 'package:pos/localization/drawer-local.dart';
import 'package:pos/localization/home-local.dart';
import 'package:pos/localization/product-local.dart';
import 'package:pos/localization/voucher-local.dart';
import 'package:pos/riverpod/selected-user.riverpod.dart';
import 'package:pos/riverpod/user.riverpod.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:pos/utils/check-role.dart';
import 'package:pos/utils/responsive.dart';
import 'package:pos/utils/route-constant.dart';

class VoucherCardPage extends ConsumerStatefulWidget {
  const VoucherCardPage({super.key});
  @override
  ConsumerState<VoucherCardPage> createState() => _VoucherCardPageState();
}

class _VoucherCardPageState extends ConsumerState<VoucherCardPage> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  String searchQuery = '';
  List<VoucherDetailModel> loadedVouchers = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final user = ref.watch(userStateProvider);
    final selected = ref.watch(selectedDataStateProvider);
    final vouchers = loadedVouchers;
    final paid = vouchers
        .where((v) => v.paidStatus == PaidStatus.paid && v.isRefund != true)
        .toList();
    final pending = vouchers
        .where((v) => v.paidStatus != PaidStatus.paid && v.isRefund != true)
        .toList();
    final refunded = vouchers.where((v) => v.isRefund == true).toList();

    return PopScope(
      canPop: true,
      child: Scaffold(
        backgroundColor: dark ? kBgDark : kBgLight,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        VoucherScreenLocale.invoiceHeroTitle.getString(context),
                        style: TextStyle(
                          color: dark ? kTextDark : kHomeInk,
                          fontSize: Responsive.font(
                            context,
                            mobile: 14,
                            tablet: 26,
                            desktop: 32,
                          ),
                          height: 1.12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        VoucherScreenLocale.invoiceHeroDescription.getString(
                          context,
                        ),
                        style: TextStyle(
                          color: dark ? kTextSubDark : const Color(0xFF9AA494),
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          _SummaryCard(
                            label: 'Paid',
                            amount: _sum(paid),
                            count: paid.length,
                            color: const Color(0xFF92AF7F),
                            dark: dark,
                          ),
                          const SizedBox(width: 10),
                          _SummaryCard(
                            label: 'Pending',
                            amount: _sum(pending),
                            count: pending.length,
                            color: const Color(0xFFD1B171),
                            dark: dark,
                          ),
                          const SizedBox(width: 10),
                          _SummaryCard(
                            label: 'Refunded',
                            amount: _sum(refunded),
                            count: refunded.length,
                            color: const Color(0xFFD99485),
                            dark: dark,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: dark ? kSurfaceDark : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: dark
                                ? Colors.white12
                                : const Color(0xFFE3EBDD),
                          ),
                        ),
                        child: Column(
                          children: [
                            TextField(
                              controller: _searchController,
                              onChanged: (value) {
                                _debounce?.cancel();
                                _debounce = Timer(
                                  const Duration(milliseconds: 300),
                                  () {
                                    if (mounted)
                                      setState(
                                        () => searchQuery = value.trim(),
                                      );
                                  },
                                );
                              },
                              style: TextStyle(
                                color: dark ? kTextDark : kHomeInk,
                                fontSize: 10,
                              ),
                              decoration: InputDecoration(
                                hintText: VoucherScreenLocale
                                    .searchVoucherPlaceholder
                                    .getString(context),
                                hintStyle: TextStyle(
                                  color: dark
                                      ? kTextSubDark
                                      : const Color(0xFFA0AC9A),
                                  fontSize: 11,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  size: 19,
                                  color: Color(0xFF9AAE8E),
                                ),
                                filled: true,
                                fillColor: dark
                                    ? Colors.white.withOpacity(.04)
                                    : const Color(0xFFFAFBF7),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(9),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _FilterBox(
                                    child:
                                        user != null &&
                                            (isAdmin(user.role) ||
                                                isManager(user.role))
                                        ? UserSelect()
                                        : Text(
                                            DrawerScreenLocale.drawerVoucher
                                                .getString(context),
                                            style: TextStyle(
                                              color: dark
                                                  ? kTextSubDark
                                                  : const Color(0xFF82917D),
                                              fontSize: 9,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _FilterBox(child: DateRangeSelect()),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              VoucherScreenLocale.voucherCode.getString(
                                context,
                              ),
                              style: TextStyle(
                                color: dark
                                    ? kTextSubDark
                                    : const Color(0xFFA0AC9A),
                                fontSize: 9,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              VoucherScreenLocale.amount.getString(context),
                              style: TextStyle(
                                color: dark
                                    ? kTextSubDark
                                    : const Color(0xFFA0AC9A),
                                fontSize: 9,
                              ),
                            ),
                          ),
                          Text(
                            VoucherScreenLocale.paidStatus.getString(context),
                            style: TextStyle(
                              color: dark
                                  ? kTextSubDark
                                  : const Color(0xFFA0AC9A),
                              fontSize: 9,
                            ),
                          ),
                          const SizedBox(width: 28),
                        ],
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: MediaQuery.sizeOf(context).height * .62,
                        child: VoucherList(
                          userId: selected?.userId,
                          startDate: selected?.startDate,
                          endDate: selected?.endDate,
                          searchQuery: searchQuery,
                          onItemsLoaded: (items) {
                            if (mounted) setState(() => loadedVouchers = items);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _sum(List<VoucherDetailModel> list) =>
      list.fold(0, (sum, item) => sum + item.total);
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.count,
    required this.color,
    required this.dark,
  });
  final String label;
  final double amount;
  final int count;
  final Color color;
  final bool dark;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 8, 12),
      decoration: BoxDecoration(
        color: dark ? kSurfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: dark ? Colors.white12 : const Color(0xFFE0E9D9),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.circle, size: 6, color: color),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: dark ? kTextSubDark : const Color(0xFF82917D),
                    fontSize: 9,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '${amount.toStringAsFixed(0)} Ks',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: dark ? kTextDark : kHomeInk,
              fontSize: Responsive.font(
                context,
                mobile: 14,
                tablet: 16,
                desktop: 18,
              ),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$count invoices',
            style: TextStyle(
              color: dark ? kTextSubDark : const Color(0xFFA0AC9A),
              fontSize: 8,
            ),
          ),
        ],
      ),
    ),
  );
}

class _FilterBox extends StatelessWidget {
  const _FilterBox({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    height: 36,
    padding: const EdgeInsets.symmetric(horizontal: 6),
    decoration: BoxDecoration(
      color: const Color(0xFFF5F8F0),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Center(child: child),
  );
}

class _InvoiceBottomNav extends StatelessWidget {
  const _InvoiceBottomNav({required this.dark});
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final muted = dark ? kTextSubDark : const Color(0xFFB1BCA5);
    return Material(
      color: Colors.transparent,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
        decoration: BoxDecoration(
          color: dark ? kSurfaceDark : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        ),
        child: Row(
          children: [
            _InvoiceNavItem(
              icon: Icons.grid_view_rounded,
              label: ProductScreenLocale.navHome.getString(context),
              color: muted,
              onTap: () => context.go(AppRoute.home),
            ),
            _InvoiceNavItem(
              icon: LucideIcons.box,
              label: ProductScreenLocale.navProducts.getString(context),
              color: muted,
              onTap: () => context.push(AppRoute.productList),
            ),
            Expanded(
              child: Center(
                child: FloatingActionButton.small(
                  onPressed: () => context.go(AppRoute.home),
                  backgroundColor: kHomeGreen,
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.add, size: 24),
                ),
              ),
            ),
            _InvoiceNavItem(
              icon: Icons.receipt_long_outlined,
              label: ProductScreenLocale.navInvoices.getString(context),
              color: kHomeGreen,
              onTap: () {},
            ),
            _InvoiceNavItem(
              icon: Icons.more_horiz,
              label: ProductScreenLocale.navMore.getString(context),
              color: muted,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceNavItem extends StatelessWidget {
  const _InvoiceNavItem({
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
