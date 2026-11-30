import 'dart:io';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/api/voucher.api.dart';
import 'package:pos/features/customer/data/model/customer-model.dart';
import 'package:pos/features/voucher/data/model/voucher-detail.dart';
import 'package:pos/features/voucher/presentation/widgets/calculation-row-discount.dart';
import 'package:pos/features/voucher/presentation/widgets/calculation-row-note.dart';
import 'package:pos/features/voucher/presentation/widgets/calculation-row-packagin-fee.dart';
import 'package:pos/features/voucher/presentation/widgets/calculation-row-payment.dart';
import 'package:pos/features/voucher/presentation/widgets/calculation-row-tax.dart';
import 'package:pos/features/voucher/presentation/widgets/calculation-row.dart';
import 'package:pos/features/voucher/presentation/widgets/calculation-selection-label.dart';
import 'package:pos/features/voucher/presentation/widgets/voucher-customer.dart';
import 'package:pos/localization/payment-local.dart';
import 'package:pos/localization/voucher-local.dart';
import 'package:pos/riverpod/voucher-detail.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:pos/utils/font-size.dart';
import 'package:pos/utils/payment-select.dart';
import 'package:pos/utils/route-constant.dart';
import 'package:pos/utils/shad-toaster.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class VoucherCalculationDialog extends ConsumerStatefulWidget {
  final List<File> photos;

  const VoucherCalculationDialog({super.key, required this.photos});

  @override
  ConsumerState<VoucherCalculationDialog> createState() =>
      _VoucherCalculationDialogState();
}

class _VoucherCalculationDialogState
    extends ConsumerState<VoucherCalculationDialog> {
  bool isDiscountByPercent = true;
  bool isLoading = false;
  int? customerId;
  Customer? newCustomer;
  VoucherDetailNotifier? _voucherDetail;

  void handleChangeAmount(String voucherId, String value) {
    final vd = ref.read(voucherDetailProvider.notifier);
    vd.updatePaymentAmount(voucherId, value);
  }

  void _addDiscount(bool val) {
    setState(() {
      isDiscountByPercent = val;
    });
  }

  Future<void> saveVoucher() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      final voucher = ref.read(voucherDetailProvider);

      if (voucher == null) {
        return;
      }

      final saveVoucherApi = await ref
          .read(voucherProvider.notifier)
          .postVoucher(
            voucher: voucher,
            files: widget.photos,
            customerId: customerId,
            customer: newCustomer,
          );

      if (saveVoucherApi["success"]) {
        if (mounted) {
          ShowToast(
            context,
            description: Text(
              VoucherScreenLocale.createdSuccess.getString(context),
              style: TextStyle(fontSize: FontSizeConfig.body(context)),
            ),
            action: Icon(
              LucideIcons.circleCheck,
              color: kGreen,
              size: FontSizeConfig.iconSize(context),
            ),
          );
        }

        _voucherDetail?.clearVoucher();

        if (mounted) {
          context.pushReplacement(
            AppRoute.receipt,
            extra: saveVoucherApi["id"],
          );
        }
      } else {
        if (mounted) {
          ShowToast(
            context,
            isError: true,
            description: Text(
              VoucherScreenLocale.successFailed.getString(context),
              style: TextStyle(fontSize: FontSizeConfig.body(context)),
            ),
            action: Icon(
              LucideIcons.circleCheck,
              color: kRed,
              size: FontSizeConfig.iconSize(context),
            ),
          );
        }
      }
    } on DioException catch (e) {
      String errorMessage = 'Voucher creation failed';

      if (e.response?.data != null && e.response?.data is Map) {
        final data = e.response!.data as Map;
        errorMessage = data['message']?.toString() ?? errorMessage;
      }

      debugPrint("Voucher Creation Failed 😣 $errorMessage");

      if (context.mounted) {
        ShowToast(
          context,
          isError: true,
          description: Text(
            errorMessage,
            style: TextStyle(
              fontSize: FontSizeConfig.body(context),
              color: kRed,
            ),
          ),
          action: Icon(
            LucideIcons.circleCheck,
            color: kRed,
            size: FontSizeConfig.iconSize(context),
          ),
        );
      }
    } catch (e) {
      debugPrint("Voucher Creation Failed 😣 ${e.toString()}");

      if (context.mounted) {
        ShowToast(
          context,
          isError: true,
          description: Text(
            VoucherScreenLocale.somethingWentWrong.getString(context),
            style: TextStyle(
              fontSize: FontSizeConfig.body(context),
              color: kRed,
            ),
          ),
          action: Icon(
            LucideIcons.circleCheck,
            color: kRed,
            size: FontSizeConfig.iconSize(context),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _voucherDetail = ref.read(voucherDetailProvider.notifier);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final voucher = ref.watch(voucherDetailProvider);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final notifier = ref.read(voucherDetailProvider.notifier);

    final surfaceColor = isDark ? kSurfaceDark : kSurfaceLight;
    final textColor = isDark ? kTextDark : kTextLight;
    final dividerColor = isDark
        ? Colors.white.withOpacity(0.08)
        : const Color(0xFFE5E7EB);

    if (voucher == null) {
      return AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 24),
        backgroundColor: surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: const SizedBox(
          width: double.maxFinite,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          ),
        ),
      );
    }

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 24),
      backgroundColor: surfaceColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? kPrimary.withOpacity(0.08)
                          : Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    rowTax(
                      ref,
                      VoucherScreenLocale.tax.getString(context),
                      textColor,
                    ),
                    const SizedBox(height: 10),
                    rowPackaginFee(
                      ref,
                      VoucherScreenLocale.packagingFee.getString(context),
                      textColor,
                    ),
                    const SizedBox(height: 10),
                    rowDiscount(
                      context,
                      ref,
                      PaymentScreenLocale.paymentDiscount.getString(context),
                      textColor,
                      addDiscount: (bool val) => _addDiscount(val),
                      isDiscountByPercent: isDiscountByPercent,
                    ),
                    const SizedBox(height: 10),
                    row(
                      context,
                      VoucherScreenLocale.total.getString(context),
                      voucher.total,
                      textColor,
                      kPrimary,
                      highlight: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // ── Paid Status ──
              sectionLabel(
                context,
                VoucherScreenLocale.paidStatus.getString(context),
                textColor,
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? kPrimary.withOpacity(0.08)
                          : Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: PaidStatus.values.map((status) {
                    final selected = voucher.paidStatus == status;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: isLoading
                              ? null
                              : () => notifier.setPaidStatus(status),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? kPrimary.withOpacity(0.10)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? kPrimary
                                    : (isDark
                                          ? Colors.white.withOpacity(0.10)
                                          : const Color(0xFFE5E7EB)),
                                width: selected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // radio circle
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: selected
                                          ? kPrimary
                                          : (isDark
                                                ? Colors.white54
                                                : Colors.black38),
                                      width: 2,
                                    ),
                                  ),
                                  child: Center(
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      width: selected ? 8 : 0,
                                      height: selected ? 8 : 0,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: kPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    _paidStatusLabel(status),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: FontSizeConfig.body2(context),
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected ? kPrimary : textColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),
              //payment section
              sectionLabel(
                context,
                PaymentScreenLocale.paymentTitle.getString(context),
                textColor,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? kPrimary.withOpacity(0.08)
                          : Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    row(
                      context,
                      PaymentScreenLocale.paidAmount.getString(context),
                      voucher.totalPaymentAmount,
                      textColor,
                      kGreen,
                    ),
                    const SizedBox(height: 10),
                    row(
                      context,
                      PaymentScreenLocale.paymentRemainingAmount.getString(
                        context,
                      ),
                      voucher.remainingPaymentAmount,
                      textColor,
                      kAmber,
                    ),
                    Divider(height: 24, color: dividerColor),
                    const SizedBox(
                      width: double.infinity,
                      child: PaymentSelectComponent(),
                    ),
                    const SizedBox(height: 12),
                    ...voucher.payments.map(
                      (e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            rowPayment(
                              e.paymentData?.id.toString() ?? '',
                              e.paymentData?.accountName ?? "None",
                              e.amount,
                              textColor,
                              Colors.black,
                              handleChangeAmount: (id, val) =>
                                  handleChangeAmount(id, val),
                            ),
                            Positioned(
                              top: -15,
                              right: -8,
                              child: GestureDetector(
                                onTap: isLoading
                                    ? null
                                    : () {
                                        if (e.paymentDataId != null) {
                                          notifier.removePaymentByid(
                                            e.paymentDataId.toString(),
                                          );
                                        }
                                      },
                                child: const CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Colors.red,
                                  child: Icon(
                                    LucideIcons.x,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              CustomerVoucher(
                onChanged: (Customer customer) {
                  setState(() {
                    if (customer.id == 0) {
                      newCustomer = customer;
                      customerId = null;
                    } else {
                      customerId = customer.id;
                      newCustomer = null;
                    }
                  });
                },
              ),
              const SizedBox(height: 16),
              rowNote(
                ref,
                VoucherScreenLocale.note.getString(context),
                textColor,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [kPrimary, kSecondary],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: kPrimary.withOpacity(0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ShadButton(
                    backgroundColor: Colors.transparent,
                    onPressed: isLoading ? null : saveVoucher,
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            VoucherScreenLocale.save.getString(context),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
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

  Widget _dashedDivider({double thickness = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const dashWidth = 4.0;
          const dashSpace = 3.0;

          final dashCount = (constraints.maxWidth / (dashWidth + dashSpace))
              .floor();

          return Flex(
            direction: Axis.horizontal,
            children: List.generate(dashCount, (_) {
              return SizedBox(
                width: dashWidth,
                height: thickness,
                child: const DecoratedBox(
                  decoration: BoxDecoration(color: Colors.black54),
                ),
              );
            }).expand((w) => [w, const SizedBox(width: dashSpace)]).toList(),
          );
        },
      ),
    );
  }

  Widget _totalRow(String label, String value, {required TextStyle style}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: style, overflow: TextOverflow.ellipsis),
          ),
          Text(value, style: style),
        ],
      ),
    );
  }

  //paid status label
  String _paidStatusLabel(PaidStatus s) {
    switch (s.name) {
      case 'paid':
        return 'Paid';
      case 'unpaid':
        return 'Unpaid';
      case 'partial':
        return 'Partial';
      default:
        return s.name;
    }
  }
}
