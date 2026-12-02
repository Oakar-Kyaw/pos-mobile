import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pos/api/account.api.dart';
import 'package:pos/component/delete-dialog.dart';
import 'package:pos/core/widgets/form-dialog.dart';
import 'package:pos/features/payment-list/presentation/widget/account-form.dart';
import 'package:pos/localization/payment-data-local.dart';
import 'package:pos/localization/payment-local.dart';
import 'package:pos/models/payment-data.dart';
import 'package:pos/riverpod/user.riverpod.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:pos/utils/check-role.dart';
import 'package:pos/utils/formatAmount.dart';
import 'package:pos/utils/shad-toaster.dart';

class PaymentDataPage extends ConsumerStatefulWidget {
  const PaymentDataPage({super.key});

  @override
  ConsumerState<PaymentDataPage> createState() => _PaymentDataPageState();
}

class _PaymentDataPageState extends ConsumerState<PaymentDataPage> {
  void _openAccountForm([PaymentData? account]) {
    showAppFormDialog<void>(
      context: context,
      title: account == null
          ? PaymentDataLocale.accountAddTitle.getString(context)
          : PaymentDataLocale.accountEditTitle.getString(context),
      description: PaymentDataLocale.accountFormDescription.getString(context),
      child: AccountForm(
        existedData: account,
        onCancel: () => Navigator.of(context).pop(),
        onSaved: () async {
          await ref.read(paymentDataProvider.notifier).refreshAccounts();
          if (mounted) Navigator.of(context).pop();
        },
      ),
    );
  }

  Future<void> _onRefresh() async {
    await ref.read(paymentDataProvider.notifier).refreshAccounts();
  }

  void _delete(PaymentData account, bool isDark) {
    showDeleteDialog(
      context,
      title: PaymentDataLocale.deleteAccountTitle.getString(context),
      description: PaymentDataLocale.deleteAccountDescription
          .getString(context)
          .replaceFirst('{name}', account.accountName),
      keepLabel: PaymentDataLocale.keepAccount.getString(context),
      deleteLabel: PaymentDataLocale.deleteAccountConfirm.getString(context),
      isDark: isDark,
      submit: () async {
        try {
          final result = await ref
              .read(paymentDataProvider.notifier)
              .deleteAccount(account.id);

          if (!mounted) return;
          if (result) {
            Navigator.of(context).pop();
            ShowToast(
              context,
              description: Text(
                PaymentScreenLocale.deletePaymentSuccess.getString(context),
              ),
            );
            await ref.read(paymentDataProvider.notifier).refreshAccounts();
          }
        } catch (_) {
          if (!mounted) return;
          ShowToast(
            context,
            description: Text(
              PaymentScreenLocale.deletePaymentFailed.getString(context),
            ),
            isError: true,
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accountState = ref.watch(paymentDataProvider);
    final accounts = accountState.maybeWhen(
      data: (items) => items,
      orElse: () => const <PaymentData>[],
    );
    final totalBalance = accounts.fold<double>(
      0,
      (sum, account) => sum + account.balance,
    );
    final user = ref.watch(userStateProvider);

    return Scaffold(
      backgroundColor: isDark ? kBgDark : kBgLight,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: _AccountHero(isDark: isDark, onAdd: _openAccountForm),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                sliver: SliverToBoxAdapter(
                  child: _BalanceCard(isDark: isDark, balance: totalBalance),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          PaymentDataLocale.accountsTitle.getString(context),
                          style: TextStyle(
                            color: isDark ? kTextDark : kHomeInk,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Total: ' + accounts.length.toString(),
                        style: TextStyle(
                          color: isDark
                              ? kTextSubDark
                              : const Color(0xFFA0AC9A),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (accountState.isLoading && accounts.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (accountState.hasError && accounts.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      'Error: ${accountState.error}',
                      style: TextStyle(
                        color: isDark ? kTextSubDark : const Color(0xFF9AA494),
                      ),
                    ),
                  ),
                )
              else if (accounts.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      PaymentDataLocale.accountNoItems.getString(context),
                      style: TextStyle(
                        color: isDark ? kTextSubDark : const Color(0xFF9AA494),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final account = accounts[index];
                      return _AccountCard(
                        account: account,
                        isDark: isDark,
                        canManage:
                            user != null &&
                            (isAdmin(user.role) || isManager(user.role)),
                        onEdit: () => _openAccountForm(account),
                        onDelete: () => _delete(account, isDark),
                      );
                    }, childCount: accounts.length),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: MediaQuery.sizeOf(context).width >= 900
                          ? 3
                          : MediaQuery.sizeOf(context).width >= 600
                          ? 2
                          : 1,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      mainAxisExtent: 326,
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

class _AccountHero extends StatelessWidget {
  const _AccountHero({required this.isDark, required this.onAdd});

  final bool isDark;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                PaymentDataLocale.accountEyebrow.getString(context),
                style: TextStyle(
                  color: isDark ? kTextSubDark : const Color(0xFF9AA494),
                  fontSize: 8,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                PaymentDataLocale.accountHeroTitle.getString(context),
                style: TextStyle(
                  color: isDark ? kTextDark : kHomeInk,
                  fontSize: 16,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.2,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                PaymentDataLocale.accountHeroDescription.getString(context),
                style: TextStyle(
                  color: isDark ? kTextSubDark : const Color(0xFF9AA494),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add, size: 16),
          label: Text(PaymentDataLocale.accountAdd.getString(context)),
          style: FilledButton.styleFrom(
            backgroundColor: kHomeGreen,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.isDark, required this.balance});

  final bool isDark;
  final double balance;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: const EdgeInsets.fromLTRB(28, 28, 24, 22),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF244539) : kHomeGreen,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -18,
            top: -34,
            child: Icon(
              LucideIcons.walletCards,
              size: 138,
              color: Colors.white.withOpacity(.08),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                PaymentDataLocale.balanceEyebrow.getString(context),
                style: const TextStyle(
                  color: Color(0xFFB9CDB2),
                  fontSize: 8,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                PaymentDataLocale.totalBalance.getString(context),
                style: const TextStyle(color: Color(0xFFB9CDB2), fontSize: 10),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatAmount(balance),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    color: Color(0xFF91AF87),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    PaymentDataLocale.balanceNote.getString(context),
                    style: const TextStyle(
                      color: Color(0xFFB9CDB2),
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.account,
    required this.isDark,
    required this.canManage,
    required this.onEdit,
    required this.onDelete,
  });

  final PaymentData account;
  final bool isDark;
  final bool canManage;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final muted = isDark ? kTextSubDark : const Color(0xFFA0AC9A);
    final ink = isDark ? kTextDark : kHomeInk;
    final iconColor = _iconColor(account.accountType);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? kSurfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE3EBDD),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _icon(account.accountType),
                  color: iconColor,
                  size: 22,
                ),
              ),
              const Spacer(),
              if (canManage) ...[
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(LucideIcons.pencil, size: 17),
                  color: const Color(0xFF789174),
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(LucideIcons.trash2, size: 17),
                  color: const Color(0xFFD08E82),
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 22),
          Text(
            account.accountName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: ink,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            account.accountNumber ??
                PaymentDataLocale.noAccountNumber.getString(context),
            style: TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: isDark ? Colors.white12 : const Color(0xFFF2F5EC),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              child: Text(
                account.accountType,
                style: TextStyle(
                  color: muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const Spacer(),
          Divider(color: muted.withOpacity(.2), height: 1),
          const SizedBox(height: 26),
          Text(
            PaymentDataLocale.availableBalance.getString(context),
            style: TextStyle(color: muted, fontSize: 10),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatAmount(account.balance),
                    style: TextStyle(
                      color: ink,
                      fontSize: 25,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -1,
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

  IconData _icon(String type) {
    switch (type.toUpperCase()) {
      case 'CASH':
        return LucideIcons.banknote;
      case 'CARD':
        return LucideIcons.smartphone;
      case 'EWALLET':
        return LucideIcons.wallet;
      default:
        return LucideIcons.creditCard;
    }
  }

  Color _iconColor(String type) {
    switch (type.toUpperCase()) {
      case 'CASH':
        return const Color(0xFF789D72);
      case 'CARD':
        return const Color(0xFF7B98B3);
      case 'EWALLET':
        return const Color(0xFF9E89B0);
      default:
        return const Color(0xFF9D9167);
    }
  }
}
