import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/api/category.api.dart';
import 'package:pos/component/loading-component.dart';
import 'package:pos/features/supplier/presentation/provider/supplier-provider.dart';
import 'package:pos/localization/category-local.dart';
import 'package:pos/localization/general-local.dart';
import 'package:pos/localization/product-local.dart';
import 'package:pos/localization/purchase-local.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class CategoriesSelect extends ConsumerStatefulWidget {
  CategoriesSelect({
    super.key,
    required this.onChanged,
    this.allCategories = true,
    this.initialValue,
    this.borderless = false,
  });
  final ValueChanged<String?> onChanged;

  ///check all supplier or not
  bool allCategories;
  //initial value
  final String? initialValue;
  final bool borderless;

  @override
  ConsumerState<CategoriesSelect> createState() => _CategoriesSelectState();
}

class _CategoriesSelectState extends ConsumerState<CategoriesSelect> {
  String? selectedValue;

  @override
  void initState() {
    super.initState();

    selectedValue = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant CategoriesSelect oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialValue != widget.initialValue) {
      setState(() {
        selectedValue = widget.initialValue;
      });
    }
  }

  void _onChanged(String? value) {
    setState(() {
      selectedValue = value;
    });

    widget.onChanged.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoryProvider);

    return categoriesAsync.when(
      data: (categories) {
        /// Build options list
        final List<ShadOption<String>> shadOptions = [
          if (widget.allCategories)
            ShadOption<String>(
              value: '',
              child: Text(GeneralScreenLocale.all.getString(context)),
            ),
          ...categories.map(
            (s) => ShadOption<String>(
              value: s.id.toString(),
              child: Text(s.title),
            ),
          ),
        ];

        // check is not empty
        if (shadOptions.isEmpty) {
          return SizedBox(
            width: 200,
            child: Text(
              CategoryScreenLocale.categoryListEmpty.getString(context),
            ),
          );
        }

        /// default selection
        selectedValue ??= shadOptions.first.value;
        return ShadSelect<String>(
          initialValue: selectedValue,
          options: shadOptions,
          placeholder: Text(
            CategoryScreenLocale.selectCategory.getString(context),
          ),
          onChanged: _onChanged,
          decoration: widget.borderless ? ShadDecoration.none : null,
          selectedOptionBuilder: (context, value) {
            final option = shadOptions.firstWhere(
              (o) => o.value == value,
              orElse: () => ShadOption<String>(
                value: '',
                child: Text(
                  CategoryScreenLocale.selectCategory.getString(context),
                ),
              ),
            );

            return option.child;
          },
        );
      },
      loading: () => const SizedBox(width: 50, child: LoadingWidget()),
      error: (err, stack) {
        return SizedBox(width: 200, child: Text('Something went wrong'));
      },
    );
  }
}
