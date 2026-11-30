import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/api/company.api.dart';
import 'package:pos/component/loading-component.dart';
import 'package:pos/core/provider.dart';
import 'package:pos/features/company/data/model/branch.dart';
import 'package:pos/features/profile/presentation/widget/edit-company-dialog.dart';
import 'package:pos/localization/company-local.dart';
import 'package:pos/riverpod/user.riverpod.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:pos/utils/font-size.dart';
import 'package:pos/utils/shad-toaster.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

bool _isValidBranchPassword(String value) =>
    RegExp(r'^(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$').hasMatch(value);

Widget _branchPasswordHint(BuildContext context) {
  return Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.only(top: 4, left: 12),
      child: Text(
        CompanyRegisterScreenLocal.branchPasswordHint.getString(context),
        style: TextStyle(
          fontSize: 11,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}

class CompanyProfileTab extends ConsumerWidget {
  const CompanyProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final user = ref.watch(userStateProvider);
    final textColor = isDark ? kTextDark : kTextLight;
    final subColor = isDark ? kTextSubDark : kTextSubLight;
    final surfaceColor = isDark ? kSurfaceDark : kSurfaceLight;

    final companyAsync = ref.watch(companyByIdProvider(user!.companyId));

    return companyAsync.when(
      loading: () => const Center(child: LoadingWidget()),
      error: (err, _) => Center(
        child: Text(
          "${CompanyRegisterScreenLocal.error.getString(context)}: $err",
          style: TextStyle(color: subColor),
        ),
      ),
      data: (company) {
        final hasLogo =
            company.photoUrl != null && company.photoUrl!.isNotEmpty;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: hasLogo
                    ? CachedNetworkImage(
                        imageUrl: company.photoUrl!,
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 96,
                          height: 96,
                          color: kPrimary.withOpacity(0.1),
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 96,
                          height: 96,
                          color: kPrimary.withOpacity(0.1),
                          child: const Icon(
                            LucideIcons.building2,
                            size: 40,
                            color: kPrimary,
                          ),
                        ),
                      )
                    : Container(
                        width: 96,
                        height: 96,
                        color: kPrimary.withOpacity(0.1),
                        child: const Icon(
                          LucideIcons.building2,
                          size: 40,
                          color: kPrimary,
                        ),
                      ),
              ),

              const SizedBox(height: 16),

              Text(
                company.name,
                style: TextStyle(
                  color: textColor,
                  fontSize: FontSizeConfig.title(context),
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 4),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: kPrimary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      company.type,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: kPrimary,
                      ),
                    ),
                  ),

                  if (company.isTrial) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: kAmber.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        CompanyRegisterScreenLocal.trial.getString(context),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: kAmber,
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 24),

              Container(
                width: double.infinity,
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
                  children: [
                    _InfoRow(
                      icon: LucideIcons.mail,
                      label: CompanyRegisterScreenLocal.companyEmail.getString(
                        context,
                      ),
                      value: company.email,
                      textColor: textColor,
                      subColor: subColor,
                    ),

                    const Divider(height: 24),

                    _InfoRow(
                      icon: LucideIcons.hash,
                      label: CompanyRegisterScreenLocal.companyCode.getString(
                        context,
                      ),
                      value:
                          company.code ??
                          CompanyRegisterScreenLocal.notAvailable.getString(
                            context,
                          ),
                      textColor: textColor,
                      subColor: subColor,
                    ),

                    const Divider(height: 24),

                    _InfoRow(
                      icon: LucideIcons.phone,
                      label: CompanyRegisterScreenLocal.companyPhone.getString(
                        context,
                      ),
                      value:
                          company.phone ??
                          CompanyRegisterScreenLocal.notAvailable.getString(
                            context,
                          ),
                      textColor: textColor,
                      subColor: subColor,
                    ),

                    const Divider(height: 24),

                    _InfoRow(
                      icon: LucideIcons.globe,
                      label: CompanyRegisterScreenLocal.country.getString(
                        context,
                      ),
                      value: company.country,
                      textColor: textColor,
                      subColor: subColor,
                    ),

                    const Divider(height: 24),

                    _InfoRow(
                      icon: LucideIcons.mapPin,
                      label: CompanyRegisterScreenLocal.companyAddress
                          .getString(context),
                      value:
                          company.address ??
                          CompanyRegisterScreenLocal.notAvailable.getString(
                            context,
                          ),
                      textColor: textColor,
                      subColor: subColor,
                    ),

                    const Divider(height: 24),

                    _InfoRow(
                      icon: LucideIcons.calendar,
                      label: CompanyRegisterScreenLocal.subscriptionEndDate
                          .getString(context),
                      value: company.subscriptionEndDate != null
                          ? DateFormat(
                              "EEE, dd MMM yyyy",
                            ).format(company.subscriptionEndDate!)
                          : CompanyRegisterScreenLocal.notAvailable.getString(
                              context,
                            ),
                      textColor: textColor,
                      subColor: subColor,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              _BranchesSection(companyId: user.companyId),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [kPrimary, kSecondary],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ShadButton(
                    backgroundColor: Colors.transparent,
                    onPressed: () async {
                      final updated = await showDialog<bool>(
                        context: context,
                        builder: (_) => EditCompanyDialog(company: company),
                      );

                      if (updated == true) {
                        ref.invalidate(companyByIdProvider(user.id));
                      }
                    },
                    child: Text(
                      CompanyRegisterScreenLocal.editCompany.getString(context),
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
        );
      },
    );
  }
}

class _BranchesSection extends ConsumerWidget {
  const _BranchesSection({required this.companyId});

  final int companyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final textColor = isDark ? kTextDark : kTextLight;
    final subColor = isDark ? kTextSubDark : kTextSubLight;
    final surfaceColor = isDark ? kSurfaceDark : kSurfaceLight;
    final branches = ref.watch(branchesByCompanyProvider(companyId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              CompanyRegisterScreenLocal.branches.getString(context),
              style: TextStyle(
                color: textColor,
                fontSize: FontSizeConfig.title(context),
                fontWeight: FontWeight.w700,
              ),
            ),
            ShadButton(
              onPressed: () async {
                final created = await showDialog<bool>(
                  context: context,
                  builder: (_) => _BranchDialog(companyId: companyId),
                );
                if (created == true && context.mounted) {
                  ref.invalidate(branchesByCompanyProvider(companyId));
                }
              },
              child: Text(
                "+ ${CompanyRegisterScreenLocal.addBranch.getString(context)}",
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        branches.when(
          loading: () => const Center(child: LoadingWidget()),
          error: (error, _) =>
              Text(error.toString(), style: TextStyle(color: subColor)),
          data: (items) {
            if (items.isEmpty) {
              return Text(
                CompanyRegisterScreenLocal.noBranches.getString(context),
                style: TextStyle(color: subColor),
              );
            }

            return Column(
              children: items
                  .map(
                    (branch) => _BranchCard(
                      branch: branch,
                      companyId: companyId,
                      surfaceColor: surfaceColor,
                      textColor: textColor,
                      subColor: subColor,
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _BranchCard extends StatelessWidget {
  const _BranchCard({
    required this.branch,
    required this.companyId,
    required this.surfaceColor,
    required this.textColor,
    required this.subColor,
  });

  final Branch branch;
  final int companyId;
  final Color surfaceColor;
  final Color textColor;
  final Color subColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.store, color: kPrimary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  branch.name,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(branch.email, style: TextStyle(color: subColor)),
                if (branch.phone?.isNotEmpty == true)
                  Text(branch.phone!, style: TextStyle(color: subColor)),
              ],
            ),
          ),
          IconButton(
            tooltip: CompanyRegisterScreenLocal.editBranch.getString(context),
            onPressed: () async {
              final updated = await showDialog<bool>(
                context: context,
                builder: (_) =>
                    _BranchDialog(companyId: companyId, branch: branch),
              );
              if (updated == true && context.mounted) {
                final container = ProviderScope.containerOf(
                  context,
                  listen: false,
                );
                container.invalidate(branchesByCompanyProvider(companyId));
              }
            },
            icon: const Icon(LucideIcons.pencil, size: 18),
          ),
          IconButton(
            tooltip: CompanyRegisterScreenLocal.resetPassword.getString(
              context,
            ),
            onPressed: () async {
              await showDialog<void>(
                context: context,
                builder: (_) => _ResetBranchPasswordDialog(branchId: branch.id),
              );
            },
            icon: const Icon(Icons.lock_reset_outlined, size: 20),
          ),
          IconButton(
            tooltip: CompanyRegisterScreenLocal.deleteBranch.getString(context),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => ShadDialog.alert(
                  closeIcon: ShadIconButton.ghost(
                    width: 30,
                    height: 30,
                    padding: EdgeInsets.zero,
                    icon: const Icon(LucideIcons.x, size: 18),
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                  closeIconPosition: ShadPosition.directional(
                    top: 14,
                    end: 14,
                    textDirection: Directionality.of(dialogContext),
                  ),
                  title: Text(
                    CompanyRegisterScreenLocal.deleteBranch.getString(
                      dialogContext,
                    ),
                  ),
                  description: Text(branch.name),
                  actions: [
                    ShadButton.outline(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: Text(
                        MaterialLocalizations.of(
                          dialogContext,
                        ).cancelButtonLabel,
                      ),
                    ),
                    ShadButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: Text(
                        MaterialLocalizations.of(
                          dialogContext,
                        ).deleteButtonTooltip,
                      ),
                    ),
                  ],
                ),
              );
              if (confirmed != true || !context.mounted) return;
              try {
                final container = ProviderScope.containerOf(
                  context,
                  listen: false,
                );
                await container
                    .read(dioServiceProvider)
                    .delete("v1/branches/${branch.id}");
                if (context.mounted) {
                  container.invalidate(branchesByCompanyProvider(companyId));
                }
              } catch (error) {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(error.toString())));
                }
              }
            },
            icon: const Icon(LucideIcons.trash2, size: 18, color: kRed),
          ),
        ],
      ),
    );
  }
}

class _BranchDialog extends ConsumerStatefulWidget {
  const _BranchDialog({required this.companyId, this.branch});

  final int companyId;
  final Branch? branch;

  @override
  ConsumerState<_BranchDialog> createState() => _BranchDialogState();
}

class _BranchDialogState extends ConsumerState<_BranchDialog> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  bool loading = false;
  bool obscurePassword = true;

  bool get editing => widget.branch != null;

  @override
  void initState() {
    super.initState();
    final branch = widget.branch;
    if (branch != null) {
      name.text = branch.name;
      email.text = branch.email;
      phone.text = branch.phone ?? '';
      address.text = branch.address ?? '';
    }
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final validEmail = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email.text.trim());
    if (name.text.trim().isEmpty) {
      ShowToast(
        context,
        isError: true,
        description: const Text(
          'Branch name is required',
          style: TextStyle(color: Colors.red),
        ),
      );
      return;
    }
    if (!validEmail) {
      ShowToast(
        context,
        isError: true,
        description: Text(
          CompanyRegisterScreenLocal.branchEmailInvalidError.getString(context),
          style: const TextStyle(color: Colors.red),
        ),
      );
      return;
    }
    if (!editing && !_isValidBranchPassword(password.text)) {
      ShowToast(
        context,
        isError: true,
        description: Text(
          CompanyRegisterScreenLocal.branchPasswordPinError.getString(context),
          style: const TextStyle(color: Colors.red),
        ),
      );
      return;
    }

    setState(() => loading = true);
    try {
      final payload = {
        "name": name.text.trim(),
        "email": email.text.trim(),
        "phone": phone.text.trim().isEmpty ? null : phone.text.trim(),
        "address": address.text.trim().isEmpty ? null : address.text.trim(),
        if (!editing) "password": password.text,
      };
      final dio = ref.read(dioServiceProvider);
      if (editing) {
        await dio.patch("v1/branches/${widget.branch!.id}", data: payload);
      } else {
        await dio.post("v1/branches", data: payload);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        ShowToast(
          context,
          isError: true,
          description: Text(
            error.toString(),
            style: const TextStyle(color: Colors.red),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ShadDialog(
      scrollable: true,
      closeIcon: ShadIconButton.ghost(
        width: 30,
        height: 30,
        padding: EdgeInsets.zero,
        icon: const Icon(LucideIcons.x, size: 18),
        onPressed: () => Navigator.of(context).pop(),
      ),
      closeIconPosition: ShadPosition.directional(
        top: 14,
        end: 14,
        textDirection: Directionality.of(context),
      ),
      title: Text(
        (editing
                ? CompanyRegisterScreenLocal.editBranch
                : CompanyRegisterScreenLocal.addBranch)
            .getString(context),
      ),
      actions: [
        ShadButton.outline(
          onPressed: loading ? null : () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        ShadButton(
          onPressed: loading ? null : submit,
          child: loading
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(CompanyRegisterScreenLocal.create.getString(context)),
        ),
      ],
      child: Material(
        type: MaterialType.transparency,
        child: SizedBox(
          width: MediaQuery.sizeOf(context).width * 0.82,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.55,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: name,
                    enabled: !loading,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.store_outlined),
                      labelText: CompanyRegisterScreenLocal.branchName
                          .getString(context),
                    ),
                  ),
                  TextField(
                    controller: email,
                    enabled: !loading,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.email_outlined),
                      labelText: CompanyRegisterScreenLocal.branchEmail
                          .getString(context),
                    ),
                  ),
                  if (!editing) ...[
                    TextField(
                      controller: password,
                      enabled: !loading,
                      obscureText: obscurePassword,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock_outline),
                        labelText: CompanyRegisterScreenLocal.branchPassword
                            .getString(context),
                        suffixIcon: IconButton(
                          onPressed: loading
                              ? null
                              : () => setState(
                                  () => obscurePassword = !obscurePassword,
                                ),
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                    ),
                    _branchPasswordHint(context),
                  ],
                  TextField(
                    controller: phone,
                    enabled: !loading,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.phone_outlined),
                      labelText: CompanyRegisterScreenLocal.branchPhone
                          .getString(context),
                    ),
                  ),
                  TextField(
                    controller: address,
                    enabled: !loading,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.location_on_outlined),
                      labelText: CompanyRegisterScreenLocal.branchAddress
                          .getString(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResetBranchPasswordDialog extends ConsumerStatefulWidget {
  const _ResetBranchPasswordDialog({required this.branchId});

  final int branchId;

  @override
  ConsumerState<_ResetBranchPasswordDialog> createState() =>
      _ResetBranchPasswordDialogState();
}

class _ResetBranchPasswordDialogState
    extends ConsumerState<_ResetBranchPasswordDialog> {
  final password = TextEditingController();
  bool loading = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!_isValidBranchPassword(password.text)) {
      ShowToast(
        context,
        isError: true,
        description: Text(
          CompanyRegisterScreenLocal.branchPasswordPinError.getString(context),
          style: const TextStyle(color: Colors.red),
        ),
      );
      return;
    }

    setState(() => loading = true);
    try {
      await ref
          .read(dioServiceProvider)
          .patch(
            "v1/branches/${widget.branchId}",
            data: {"password": password.text},
          );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ShowToast(
          context,
          isError: true,
          description: Text(
            error.toString(),
            style: const TextStyle(color: Colors.red),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ShadDialog(
      scrollable: true,
      closeIcon: ShadIconButton.ghost(
        width: 30,
        height: 30,
        padding: EdgeInsets.zero,
        icon: const Icon(LucideIcons.x, size: 18),
        onPressed: () => Navigator.of(context).pop(),
      ),
      closeIconPosition: ShadPosition.directional(
        top: 14,
        end: 14,
        textDirection: Directionality.of(context),
      ),
      title: Text(CompanyRegisterScreenLocal.resetPassword.getString(context)),
      child: Material(
        type: MaterialType.transparency,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.45,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: password,
                  enabled: !loading,
                  obscureText: obscurePassword,
                  autofocus: true,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock_outline),
                    labelText: CompanyRegisterScreenLocal.branchPassword
                        .getString(context),
                    suffixIcon: IconButton(
                      onPressed: loading
                          ? null
                          : () => setState(
                              () => obscurePassword = !obscurePassword,
                            ),
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                ),
                _branchPasswordHint(context),
              ],
            ),
          ),
        ),
      ),
      actions: [
        ShadButton.outline(
          onPressed: loading ? null : () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        ShadButton(
          onPressed: loading ? null : submit,
          child: loading
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  CompanyRegisterScreenLocal.resetPassword.getString(context),
                ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.textColor,
    required this.subColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color textColor;
  final Color subColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: subColor),
        const SizedBox(width: 10),

        Expanded(
          child: Text(
            label,
            maxLines: 3,
            style: TextStyle(color: subColor, fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ),

        const SizedBox(width: 8),

        Flexible(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
