import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/api/account.api.dart';
import 'package:pos/localization/payment-local.dart';
import 'package:pos/models/payment-data.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:pos/utils/font-size.dart';
import 'package:pos/utils/shad-toaster.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:pos/localization/payment-data-local.dart';

class AccountForm extends ConsumerStatefulWidget {
  final PaymentData? existedData;
  final Future<void> Function()? onSaved;
  final VoidCallback? onCancel;
  const AccountForm({super.key, this.existedData, this.onSaved, this.onCancel});

  @override
  ConsumerState<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends ConsumerState<AccountForm> {
  final _formKey = GlobalKey<ShadFormState>();
  final nameController = TextEditingController();
  final accountNameController = TextEditingController();
  final accountNumberController = TextEditingController();
  final balanceController = TextEditingController();

  String accountType = "BANK";
  bool isSubmitting = false;
  int balance = 0;

  @override
  void initState() {
    super.initState();
    _fillForm();
  }

  @override
  void didUpdateWidget(covariant AccountForm oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.existedData != oldWidget.existedData) {
      _fillForm();
    }
  }

  void _fillForm() {
    final data = widget.existedData;

    if (data == null) {
      accountType = 'CASH';
      balanceController.text = '0';
      return;
    }

    accountNameController.text = data.accountName;
    accountNumberController.text = data.accountNumber ?? '';
    balanceController.text = data.balance.toString();
    accountType = data.accountType;
  }

  Future<void> submit() async {
    if (isSubmitting) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    bool success = false;
    if (widget.existedData == null) {
      success = await ref
          .read(paymentDataProvider.notifier)
          .createAccount(
            accountName: accountNameController.text,
            accountNumber: accountNumberController.text.isEmpty
                ? null
                : accountNumberController.text,
            accountType: accountType,
            balance: double.parse(balanceController.text),
            isActive: true,
          );
    } else if (widget.existedData != null) {
      success = await ref
          .read(paymentDataProvider.notifier)
          .updateAccount(
            id: widget.existedData!.id,
            accountName: accountNameController.text,
            accountNumber: accountNumberController.text.isEmpty
                ? null
                : accountNumberController.text,
            accountType: accountType,
            balance: double.parse(balanceController.text),
            isActive: true,
          );
    }

    if (success) {
      _formKey.currentState!.reset();
      accountNameController.clear();
      accountNumberController.clear();
      balanceController.clear();
      setState(() => accountType = "CASH");

      await widget.onSaved?.call(); // notify parent

      ShowToast(
        context,
        description: Text(
          widget.existedData != null
              ? PaymentDataLocale.accountEditSuccess.getString(context)
              : PaymentDataLocale.accountSaveSuccess.getString(context),
          style: TextStyle(fontSize: FontSizeConfig.title(context)),
        ),
      );
    } else {
      ShowToast(
        context,
        description: Text(
          widget.existedData != null
              ? PaymentDataLocale.accountEditFailed.getString(context)
              : PaymentDataLocale.accountSaveFailed.getString(context),
          style: TextStyle(fontSize: FontSizeConfig.title(context)),
        ),
        borderColor: Colors.redAccent,
        action: Icon(Icons.close, color: Colors.redAccent),
      );
    }

    if (mounted) setState(() => isSubmitting = false);
  }

  String? requiredValidator(String? value, BuildContext context) {
    if (value == null || value.trim().isEmpty) {
      return PaymentDataLocale.accountValidationError.getString(context);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final paymentMethodCollections = {
      'CASH': PaymentScreenLocale.paymentCash.getString(context),
      'BANK': PaymentScreenLocale.paymentBank.getString(context),
      'CARD': PaymentScreenLocale.paymentCard.getString(context),
      'EWALLET': PaymentScreenLocale.paymentEWallet.getString(context),
    };

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isDark ? kTextDark : const Color(0xFF789174),
        ),
      ),
    );

    Widget placeholder(String text) => Text(
      text,
      style: const TextStyle(fontSize: 13, color: Color(0xFFB0BBA9)),
    );

    final inputStyle = TextStyle(
      fontSize: 16,
      color: isDark ? kTextDark : kHomeInk,
    );

    //  print("exist data is: ${widget.existedData?.accountType}");
    return ShadForm(
      key: _formKey,
      child: Column(
        children: [
          // name
          ShadInputFormField(
            controller: accountNameController,
            validator: (v) => requiredValidator(v, context),
            label: label(PaymentDataLocale.bankName.getString(context)),
            style: inputStyle,
            placeholder: placeholder(
              PaymentDataLocale.accountNamePlaceholder.getString(context),
            ),
          ),
          const SizedBox(height: 20),

          /// ── Account Number ─────────────────
          ShadInputFormField(
            controller: accountNumberController,
            validator: (v) => requiredValidator(v, context),
            keyboardType: TextInputType.number,
            label: label(PaymentDataLocale.accountNumber.getString(context)),
            style: inputStyle,
            placeholder: placeholder(
              PaymentDataLocale.accountNumberPlaceholder.getString(context),
            ),
          ),
          const SizedBox(height: 20),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    label(PaymentDataLocale.type.getString(context)),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ShadSelect<String>(
                        initialValue: widget.existedData?.accountType ?? 'CASH',
                        minWidth: 0,
                        maxWidth: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        selectedOptionBuilder: (context, value) => Text(
                          paymentMethodCollections[value] ?? value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: inputStyle.copyWith(fontSize: 13),
                        ),
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => accountType = value);
                        },
                        options: paymentMethodCollections.entries.map(
                          (e) => ShadOption(
                            value: e.key,
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                children: [
                                  Icon(
                                    _paymentIcon(e.key),
                                    size: 16,
                                    color: kHomeGreen,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(e.value),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: ShadInputFormField(
                  controller: balanceController,
                  validator: (v) => requiredValidator(v, context),
                  keyboardType: TextInputType.number,
                  label: label(
                    PaymentDataLocale.balanceLabel.getString(context),
                  ),
                  style: inputStyle,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  scrollPadding: const EdgeInsets.only(bottom: 180),
                  placeholder: placeholder('0'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              if (widget.onCancel != null) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: isSubmitting ? null : widget.onCancel,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF82917D),
                      side: const BorderSide(color: Color(0xFFE0E7D8)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    child: Text(PaymentDataLocale.cancel.getString(context)),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton.icon(
                  onPressed: isSubmitting ? null : submit,
                  icon: isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check, size: 17),
                  label: Text(
                    widget.existedData != null
                        ? PaymentDataLocale.editButton.getString(context)
                        : PaymentDataLocale.saveButton.getString(context),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: kHomeGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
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

  IconData _paymentIcon(String type) {
    switch (type) {
      case 'CASH':
        return LucideIcons.banknote;
      case 'BANK':
        return LucideIcons.landmark;
      case 'CARD':
        return LucideIcons.creditCard;
      case 'EWALLET':
        return LucideIcons.wallet;
      default:
        return LucideIcons.circleDollarSign;
    }
  }
}
