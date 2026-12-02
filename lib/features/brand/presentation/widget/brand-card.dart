import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pos/component/delete-dialog.dart';
import 'package:pos/features/brand/data/model/brand.dart';
import 'package:pos/features/brand/presentation/provider/brand-provider.dart';
import 'package:pos/localization/brand-local.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:pos/utils/shad-toaster.dart';

class BrandCard extends ConsumerWidget {
  const BrandCard({
    super.key,
    required this.brands,
    required this.onAdd,
    required this.onEdit,
  });

  final List<Brand> brands;
  final VoidCallback onAdd;
  final ValueChanged<Brand> onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? kTextDark : kHomeInk;
    final muted = isDark ? kTextSubDark : const Color(0xFF9AA494);
    final crossAxisCount = MediaQuery.sizeOf(context).width >= 900 ? 4 : 2;

    return SliverGrid(
      delegate: SliverChildBuilderDelegate((context, index) {
        if (index == brands.length) {
          return _AddBrandCard(onTap: onAdd, muted: muted);
        }

        final brand = brands[index];
        final avatarColor = _avatarColor(index);
        return Container(
          padding: const EdgeInsets.all(16),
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
                      color: avatarColor.withOpacity(.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      brand.name.characters.first.toUpperCase(),
                      style: TextStyle(
                        color: avatarColor,
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => onEdit(brand),
                    icon: const Icon(LucideIcons.pencil, size: 16),
                    color: isDark ? kTextSubDark : const Color(0xFF789174),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 24,
                      minHeight: 24,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _confirmDelete(context, ref, brand),
                    icon: const Icon(LucideIcons.trash2, size: 16),
                    color: const Color(0xFFD08E82),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 24,
                      minHeight: 24,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                brand.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '1 ' + BrandScreenLocale.brandProducts.getString(context),
                style: TextStyle(color: muted, fontSize: 9),
              ),
              const Spacer(),
              Divider(color: muted.withOpacity(.2), height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    BrandScreenLocale.brandViewProducts.getString(context),
                    style: TextStyle(color: muted, fontSize: 9),
                  ),
                  const Spacer(),
                  Icon(Icons.arrow_forward, color: muted, size: 16),
                ],
              ),
            ],
          ),
        );
      }, childCount: brands.length + 1),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        mainAxisExtent: 208,
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Brand brand) async {
    if (brand.id == null) return;
    try {
      final deleted = await ref
          .read(brandProvider.notifier)
          .deleteBrand(brand.id!);
      if (!context.mounted) return;
      if (deleted) Navigator.of(context).pop();
      ShowToast(
        context,
        description: Text(
          deleted
              ? BrandScreenLocale.brandDeleteSuccess.getString(context)
              : BrandScreenLocale.brandDeleteError.getString(context),
        ),
        isError: !deleted,
      );
      if (deleted) ref.invalidate(brandProvider);
    } catch (_) {
      if (!context.mounted) return;
      ShowToast(
        context,
        description: Text(
          BrandScreenLocale.brandDeleteError.getString(context),
        ),
        isError: true,
      );
    }
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Brand brand) {
    showDeleteDialog(
      context,
      title: BrandScreenLocale.brandDeleteTitle.getString(context),
      description: BrandScreenLocale.brandDeleteDescription
          .getString(context)
          .replaceFirst('{name}', brand.name),
      keepLabel: BrandScreenLocale.brandKeep.getString(context),
      deleteLabel: BrandScreenLocale.brandDeleteConfirm.getString(context),
      isDark: Theme.of(context).brightness == Brightness.dark,
      submit: () => _delete(context, ref, brand),
    );
  }

  Color _avatarColor(int index) {
    const colors = [
      Color(0xFF6D8B69),
      Color(0xFFA48DB7),
      Color(0xFFD39770),
      Color(0xFFB1A875),
      Color(0xFF7898B5),
    ];
    return colors[index % colors.length];
  }
}

class _AddBrandCard extends StatelessWidget {
  const _AddBrandCard({required this.onTap, required this.muted});

  final VoidCallback onTap;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: muted.withOpacity(.45)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFE8EFDE),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFD1DEC0)),
              ),
              child: const Icon(Icons.add, color: Color(0xFF8DA078)),
            ),
            const SizedBox(height: 12),
            Text(
              BrandScreenLocale.brandNewName.getString(context),
              style: TextStyle(color: muted, fontSize: 10),
            ),
            const SizedBox(height: 8),
            Text(
              BrandScreenLocale.brandAddCollection.getString(context),
              style: TextStyle(color: muted.withOpacity(.7), fontSize: 8),
            ),
          ],
        ),
      ),
    );
  }
}
