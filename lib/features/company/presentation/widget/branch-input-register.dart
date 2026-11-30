import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:pos/localization/company-local.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:pos/utils/font-size.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class BranchInputRegister extends StatelessWidget {
  const BranchInputRegister({
    super.key,
    required this.textColor,
    required List<BranchInputControllers> branchInputs,
    required this.isLoading,
    required this.branch,
    required this.index,
    required this.requiredValidator,
    required this.label,
    required this.emailValidator,
    required this.onRemove,
  }) : _branchInputs = branchInputs;

  final Color textColor;
  final List<BranchInputControllers> _branchInputs;
  final bool isLoading;
  final BranchInputControllers branch;
  final int index;
  final String? Function(String? value, BuildContext context) requiredValidator;
  final Widget Function(String text) label;
  final String? Function(String? value, BuildContext context) emailValidator;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Branch ${index + 1}",
                style: TextStyle(
                  fontSize: FontSizeConfig.body(context),
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
              if (_branchInputs.length > 1)
                ShadButton.ghost(
                  onPressed: isLoading ? null : onRemove,
                  child: const Icon(LucideIcons.trash2, color: kRed, size: 18),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ShadInputFormField(
            controller: branch.name,
            enabled: !isLoading,
            validator: (v) => requiredValidator(v, context),
            label: label(
              "${CompanyRegisterScreenLocal.branchName.getString(context)} ${index + 1}",
            ),
          ),
          const SizedBox(height: 8),
          ShadInputFormField(
            controller: branch.email,
            enabled: !isLoading,
            validator: (v) => emailValidator(v, context),
            keyboardType: TextInputType.emailAddress,
            label: label(
              "${CompanyRegisterScreenLocal.branchEmail.getString(context)} ${index + 1}",
            ),
          ),
          const SizedBox(height: 8),
          ShadInputFormField(
            controller: branch.password,
            enabled: !isLoading,
            validator: (v) => requiredValidator(v, context),
            obscureText: true,
            label: label(
              "${CompanyRegisterScreenLocal.branchPassword.getString(context)} ${index + 1}",
            ),
          ),
        ],
      ),
    );
  }
}

class BranchInputControllers {
  BranchInputControllers()
    : name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController();

  final TextEditingController name;
  final TextEditingController email;
  final TextEditingController password;

  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
  }
}
