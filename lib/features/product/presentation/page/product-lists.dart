import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pos/api/product.api.dart';
import 'package:pos/component/loading-component.dart';
import 'package:pos/component/no-item-found-widget.dart';
import 'package:pos/features/product/presentation/widget/product-form.dart';
import 'package:pos/models/product.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:pos/utils/responsive.dart';
import 'package:pos/localization/product-local.dart';

class ProductLists extends ConsumerStatefulWidget {
  const ProductLists({
    super.key,
    this.searchQuery = '',
    this.categoryId,
    this.brandId,
  });
  final String searchQuery;
  final int? categoryId;
  final int? brandId;
  @override
  ConsumerState<ProductLists> createState() => _ProductListsState();
}

class _ProductListsState extends ConsumerState<ProductLists> {
  late final PagingController<int, Product> _controller;
  @override
  void initState() {
    super.initState();
    _controller = PagingController<int, Product>(
      getNextPageKey: (state) =>
          state.lastPageIsEmpty ? null : state.nextIntPageKey,
      fetchPage: (page) => ref
          .read(productProvider.notifier)
          .getProductLists(
            page.toString(),
            '20',
            search: widget.searchQuery,
            categoryId: widget.categoryId,
            brandId: widget.brandId,
          ),
    );
  }

  @override
  void didUpdateWidget(covariant ProductLists oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery ||
        oldWidget.categoryId != widget.categoryId ||
        oldWidget.brandId != widget.brandId) {
      _controller.refresh();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final border = dark ? Colors.white12 : const Color(0xFFE5EBDD);
    final surface = dark ? kSurfaceDark : Colors.white;
    final sub = dark ? kTextSubDark : const Color(0xFFA0AC9A);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(40, 0, 40, 0),
          child: Row(
            children: [
              const SizedBox(width: 55),
              Expanded(
                flex: 5,
                child: Text(
                  ProductScreenLocale.productName.getString(context),
                  style: TextStyle(color: sub, fontSize: 9),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Text(
                  ProductScreenLocale.productPrice.getString(context),
                  style: TextStyle(color: sub, fontSize: 9),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  ProductScreenLocale.productStock.getString(context),
                  style: TextStyle(color: sub, fontSize: 9),
                ),
              ),
              const SizedBox(width: 52),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => _controller.refresh(),
            child: PagingListener(
              controller: _controller,
              builder: (context, state, fetchNextPage) =>
                  PagedListView<int, Product>(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                    state: state,
                    fetchNextPage: fetchNextPage,
                    builderDelegate: PagedChildBuilderDelegate<Product>(
                      firstPageProgressIndicatorBuilder: (_) =>
                          const LoadingWidget(),
                      newPageProgressIndicatorBuilder: (_) =>
                          const LoadingWidget(),
                      noItemsFoundIndicatorBuilder: (_) =>
                          NoItemFoundWidget(subColor: sub),
                      itemBuilder: (context, product, index) => _ProductRow(
                        product: product,
                        dark: dark,
                        border: border,
                        surface: surface,
                        sub: sub,
                        onSaved: () => _controller.refresh(),
                      ),
                    ),
                  ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.dark,
    required this.border,
    required this.surface,
    required this.sub,
    required this.onSaved,
  });
  final Product product;
  final bool dark;
  final Color border;
  final Color surface;
  final Color sub;
  final VoidCallback onSaved;
  @override
  Widget build(BuildContext context) {
    final low =
        (product.minStock ?? 0) > 0 && product.stock <= (product.minStock ?? 0);
    final iconColor = low ? const Color(0xFFB5A159) : const Color(0xFF94AF82);
    final text = dark ? kTextDark : kHomeInk;
    return Container(
      decoration: BoxDecoration(
        color: surface,
        border: Border(bottom: BorderSide(color: border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      child: Row(
        children: [
          _ProductImage(url: product.photoUrl, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: text,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  product.category?.title ??
                      ProductScreenLocale.uncategorized.getString(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: sub, fontSize: 9),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _money(product.price),
                  style: TextStyle(color: text, fontSize: 12),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Icon(
                  Icons.circle,
                  size: 6,
                  color: low
                      ? const Color(0xFFD1B171)
                      : const Color(0xFF9CBC84),
                ),
                const SizedBox(width: 7),
                Text(
                  '${product.stock}',
                  style: TextStyle(
                    color: low
                        ? const Color(0xFFC39D50)
                        : const Color(0xFF8DAF77),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 54,
            child: Column(
              children: [
                IconButton(
                  onPressed: () => showGeneralDialog<void>(
                    context: context,
                    barrierDismissible: true,
                    barrierLabel: ProductScreenLocale.editProduct.getString(
                      context,
                    ),
                    barrierColor: Colors.black.withOpacity(.18),
                    transitionDuration: const Duration(milliseconds: 220),
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                          child: Center(
                            child: _EditProductDialog(
                              product: product,
                              onSaved: onSaved,
                            ),
                          ),
                        ),
                    transitionBuilder:
                        (context, animation, secondaryAnimation, child) {
                          final curved = CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          );
                          return FadeTransition(
                            opacity: curved,
                            child: ScaleTransition(
                              scale: Tween<double>(
                                begin: .96,
                                end: 1,
                              ).animate(curved),
                              child: child,
                            ),
                          );
                        },
                  ),
                  icon: Icon(
                    LucideIcons.pencil,
                    size: 17,
                    color: dark ? kTextSubDark : const Color(0xFF92A68A),
                  ),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 27,
                    minHeight: 27,
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: Icon(
                    LucideIcons.trash2,
                    size: 16,
                    color: dark ? kTextSubDark : const Color(0xFFD38D7E),
                  ),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 27,
                    minHeight: 27,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _money(double value) => value % 1 == 0
      ? value.toInt().toString().replaceAllMapped(
          RegExp(r'(?<=\d)(?=(\d{3})+(?!\d))'),
          (_) => ',',
        )
      : value.toStringAsFixed(2);
}

class _EditProductDialog extends StatelessWidget {
  const _EditProductDialog({required this.product, required this.onSaved});
  final Product product;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 760),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: dark ? kSurfaceDark : const Color(0xFFFFFEFA),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ProductScreenLocale.organized.getString(context),
                            style: TextStyle(
                              color: dark
                                  ? kTextSubDark
                                  : const Color(0xFF9AA88E),
                              fontSize: 8,
                              letterSpacing: 1.8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            ProductScreenLocale.editProduct.getString(context),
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
                          const SizedBox(height: 6),
                          Text(
                            ProductScreenLocale.addProductSubtitle.getString(
                              context,
                            ),
                            style: TextStyle(
                              color: dark
                                  ? kTextSubDark
                                  : const Color(0xFFA0AE98),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close,
                        color: dark ? kTextSubDark : const Color(0xFF93A18B),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                indent: 24,
                endIndent: 24,
                color: dark ? Colors.white12 : const Color(0xFFE8EDE1),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
                  child: ProductForm(
                    dialogStyle: true,
                    product: product,
                    onSaved: onSaved,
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

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.url, required this.color});
  final String? url;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final image = url;
    return Container(
      width: 43,
      height: 49,
      decoration: BoxDecoration(
        color: color.withOpacity(.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: image == null || image.isEmpty
            ? Icon(LucideIcons.package, color: color, size: 21)
            : CachedNetworkImage(
                imageUrl: image,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) =>
                    Icon(LucideIcons.package, color: color, size: 21),
              ),
      ),
    );
  }
}
