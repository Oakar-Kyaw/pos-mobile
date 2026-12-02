import 'dart:async';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:pos/api/category.api.dart';
import 'package:pos/api/product.api.dart';
import 'package:pos/component/app-bar.dart';
import 'package:pos/component/loading-component.dart';
import 'package:pos/core/network/socket/socket-provider.dart';
import 'package:pos/core/utils/bottom-navigation.dart';
import 'package:pos/core/widgets/app-local-notification.dart';
import 'package:pos/features/brand/presentation/provider/brand-provider.dart';
import 'package:pos/features/company/presentation/provider/company.riverpod.dart';
import 'package:pos/features/voucher/data/model/voucher-detail.dart';
import 'package:pos/localization/brand-local.dart';
import 'package:pos/localization/category-local.dart';
import 'package:pos/localization/drawer-local.dart';
import 'package:pos/localization/home-local.dart';
import 'package:pos/localization/localization.dart';
import 'package:pos/localization/voucher-local.dart';
import 'package:pos/models/product.dart';
import 'package:pos/riverpod/user.riverpod.dart';
import 'package:pos/riverpod/voucher-detail.dart';
import 'package:pos/riverpod/login-check.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:pos/utils/drawer.dart';
import 'package:pos/utils/font-size.dart';
import 'package:pos/utils/responsive.dart';
import 'package:pos/utils/route-constant.dart';
import 'package:pos/utils/secure-storage.dart';
import 'package:pos/utils/shad-toaster.dart';
import 'package:print_bluetooth_thermal/post_code.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class MyHomePage extends ConsumerStatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  ConsumerState<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends ConsumerState<MyHomePage> {
  late final PagingController<int, Product> _pagingController;
  int? categoryId;
  int? brandId;

  String limit = "40";
  @override
  void initState() {
    super.initState();
    _pagingController = PagingController<int, Product>(
      getNextPageKey: (state) =>
          state.lastPageIsEmpty ? null : state.nextIntPageKey,
      fetchPage: (pageKey) => ref
          .read(productProvider.notifier)
          .getProductLists(
            pageKey.toString(),
            limit,
            search: _searchQuery.isEmpty ? null : _searchQuery,
            categoryId: categoryId,
            brandId: brandId,
          ),
    );
    _connect();
    _listenProductProgress();
  }

  final secureStorage = SecureStorage();

  // ── Search state ─────────────────────────────
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _searchQuery = '';
  StreamSubscription<Map<String, dynamic>>? _productProgressSubscription;

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      setState(() {
        _searchQuery = value.trim();
      });
      _pagingController.refresh();
    });
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _searchQuery = '';
        _pagingController.refresh();
      }
    });
  }

  Future<void> _toggleLanguage() async {
    final currentCode = localization.currentLocale?.languageCode ?? 'en';
    final nextCode = currentCode == 'mm' ? 'en' : 'mm';
    localization.translate(nextCode);
    await secureStorage.saveLanguageSetting(nextCode);
    if (mounted) setState(() {});
  }

  void setVoucher() {
    VoucherDetailModel voucherDetailModel = VoucherDetailModel(
      id: 0,
      items: [],
      payments: [],
      total: 0,
      type: "draft",
      paidStatus: PaidStatus.paid,
    );
    ref.read(voucherDetailProvider.notifier).setVoucher(voucherDetailModel);
  }

  void selectedItems(ItemModel item) {
    debugPrint("Select item: 📱 ${item.avgCostPrice}");
    ref.read(voucherDetailProvider.notifier).addItem(item);
  }

  void clearSelectedItem(int id) {
    ref.read(voucherDetailProvider.notifier).removeItem(id);
  }

  //connect socket
  void _connect() {
    final user = ref.read(userStateProvider);
    if (user == null) {
      return;
    }
    final socketClient = ref.read(socketClientProvider);
    socketClient.connect(
      baseUrl: "${dotenv.env["BACKEND_URL"]}/socket",
      userId: user.id,
    );
  }

  void _listenProductProgress() {
    final socketClient = ref.read(socketClientProvider);

    _productProgressSubscription = socketClient.productProgressStream.listen((
      data,
    ) async {
      try {
        final percent = (data['percent'] as num?)?.toInt() ?? 0;
        final processed = (data['processed'] as num?)?.toInt() ?? 0;
        final total = (data['total'] as num?)?.toInt() ?? 0;

        print('📦 Product progress: $percent%');
        print('📦 Processed: $processed / $total');

        if (total <= 0) {
          return;
        }

        // // Import completed
        if (percent >= 100 || processed >= total) {
          await AppLocalNotification().showProductCompletedNotification(
            notiId: 1001,
            title: 'Product Import Completed',
            body: '$processed of $total products imported successfully',
          );

          return;
        }

        // Import is still processing
        await AppLocalNotification().showProductUploadProgress(
          notiId: 1001,
          title: 'Product Import',
          body: 'Processing $processed of $total products',
          progress: processed,
          maxProgress: total,
        );
      } catch (e) {
        print('❌ Product progress notification error: $e');
      }
    });
  }

  //categories on change
  void _onChangedCate(int? v) {
    debugPrint("category is $v");
    setState(() {
      categoryId = v;
    });
    _pagingController.refresh();
  }

  //brand on change
  void _onChangedBrand(int? v) {
    debugPrint("brand is $v");
    setState(() {
      brandId = v;
    });
    _pagingController.refresh();
  }

  //Product On Tap
  void _productOntap(VoucherDetailModel? voucher, Product item) {
    if (voucher == null) {
      _onChangedProduct(true, item);
      return;
    }
    final exists = voucher.items.any((s) => s.id == item.id);
    if (exists) {
      ref.read(voucherDetailProvider.notifier).updateQuantity(item.id, 1);
    } else {
      _onChangedProduct(true, item);
    }
  }

  //on change or on select product
  void _onChangedProduct(bool? value, Product item) {
    setState(() {
      if (value == true) {
        if (ref.read(voucherDetailProvider) == null) {
          setVoucher();
        }
        selectedItems(
          ItemModel(
            id: item.id,
            productId: item.id,
            product: item,
            name: item.name,
            quantity: 1,
            price: item.price,
            costPrice: item.costPrice ?? 0,
            avgCostPrice: item.avgCostPrice,
            photoUrl: item.photoUrl,
          ),
        );
      } else {
        clearSelectedItem(item.id);
      }
    });
  }

  void _createVoucher(VoucherDetailModel? voucher) {
    if (voucher == null || voucher.items.isEmpty) {
      ShowToast(
        context,
        isError: true,
        description: Text(
          HomeScreenLocale.pleaseAddProduct.getString(context),
          style: TextStyle(color: kRed),
        ),
      );
      return;
    } else {
      context.pushNamed(AppRoute.createVoucher);
    }
  }

  @override
  void dispose() {
    _productProgressSubscription?.cancel();
    _pagingController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final bgColor = isDark ? kBgDark : kHomeCream;
    final company = ref.watch(companyStateProvider);
    final loggedInUser = ref.watch(userStateProvider);
    final voucher = ref.watch(voucherDetailProvider);
    final languageCode = localization.currentLocale?.languageCode ?? 'en';
    final languageLabel = languageCode == 'mm'
        ? DrawerScreenLocale.drawerMyanmar.getString(context)
        : DrawerScreenLocale.drawerEnglish.getString(context);
    final greeting = DateTime.now().hour < 12
        ? HomeScreenLocale.greetingMorning.getString(context)
        : HomeScreenLocale.greetingEvening.getString(context);
    final rawName = loggedInUser?.firstName?.trim().isNotEmpty == true
        ? loggedInUser!.firstName!.trim()
        : (loggedInUser?.email.split('@').first ?? 'there');
    final firstName = rawName.split(RegExp(r'\s+')).first;

    // Brand / Category list for the horizontal chips
    // (assumes AsyncValue<List<...>> with `id` and `name` on each item)
    final List<dynamic> brands = ref
        .watch(brandProvider)
        .maybeWhen(data: (d) => d as List<dynamic>, orElse: () => <dynamic>[]);
    final List<dynamic> categories = ref
        .watch(categoryProvider)
        .maybeWhen(data: (d) => d as List<dynamic>, orElse: () => <dynamic>[]);

    return Scaffold(
      backgroundColor: bgColor,
      drawer: CustomerDrawer(
        isLoggedIn: ref.watch(checkLoginProvider),
      ).buildDrawer(context),
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: Builder(
          builder: (context) => IconButton(
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const Icon(LucideIcons.menu, color: kHomeInk),
          ),
        ),
        title: Text(
          company?.name ?? HomeScreenLocale.homeTitle.getString(context),
          style: const TextStyle(
            color: kHomeInk,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          InkWell(
            onTap: _toggleLanguage,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              margin: const EdgeInsets.only(right: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: kHomeSoftGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    LucideIcons.languages,
                    size: 14,
                    color: kHomeGreen,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    languageLabel,
                    style: const TextStyle(
                      color: kHomeGreen,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            onPressed: () => context.pushNamed(AppRoute.productBarcodeScan),
            icon: const Icon(LucideIcons.scanBarcode),
          ),
          IconButton(
            onPressed: () {
              context.pushNamed(AppRoute.printer);
            },
            icon: const Icon(LucideIcons.printer),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(brandProvider);
          ref.invalidate(categoryProvider);
          _pagingController.refresh();
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '$greeting, $firstName',
                  style: const TextStyle(
                    color: kHomeInk,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            // ── Search bar ─────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
              child: TextField(
                controller: _searchController,
                autofocus: false,
                onChanged: _onSearchChanged,
                textInputAction: TextInputAction.search,
                cursorColor: kPrimary,
                style: TextStyle(
                  fontSize: FontSizeConfig.body1(context),
                  fontWeight: FontWeight.w500,
                  color: isDark ? kTextDark : Colors.black87,
                ),
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                decoration: InputDecoration(
                  hintText: HomeScreenLocale.searchProduct.getString(context),
                  hintStyle: TextStyle(
                    fontSize: FontSizeConfig.body1(context),
                    color: isDark ? Colors.white : Colors.black45,
                  ),
                  filled: true,
                  fillColor: isDark
                      ? Colors.white.withOpacity(0.08)
                      : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  prefixIcon: Icon(
                    LucideIcons.search,
                    size: 20,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                  prefixIconConstraints: const BoxConstraints(minWidth: 48),
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _searchController,
                    builder: (context, value, _) {
                      if (value.text.isEmpty) return const SizedBox.shrink();
                      return IconButton(
                        icon: Icon(
                          LucideIcons.x,
                          size: 18,
                          color: isDark ? Colors.white : Colors.black54,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      );
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: kHomeInk.withOpacity(.12)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: kHomeInk.withOpacity(.12)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: kHomeGreen, width: 1.5),
                  ),
                ),
              ),
            ),

            // ── Product Grid ─────────────────────────────
            Expanded(
              child: PagingListener(
                controller: _pagingController,
                builder: (context, state, fetchNextPage) {
                  return Column(
                    children: [
                      // ...(voucher?.items.isNotEmpty ?? false)
                      //     ? [
                      //         const SizedBox(height: 20),
                      //         SizedBox(
                      //           height: 110,
                      //           child: GridView.builder(
                      //             scrollDirection: Axis.horizontal,
                      //             padding: const EdgeInsets.symmetric(
                      //               horizontal: 8,
                      //             ),
                      //             gridDelegate:
                      //                 const SliverGridDelegateWithFixedCrossAxisCount(
                      //                   crossAxisCount: 1,
                      //                   mainAxisSpacing: 8,
                      //                   childAspectRatio: 0.9,
                      //                 ),
                      //             itemCount: voucher!.items.length,
                      //             itemBuilder: (context, index) {
                      //               final selectedItem = voucher.items[index];

                      //               return SizedBox(
                      //                 width: 90,
                      //                 child: Stack(
                      //                   children: [
                      //                     Positioned.fill(
                      //                       child: ClipRRect(
                      //                         borderRadius:
                      //                             BorderRadius.circular(10),
                      //                         child:
                      //                             selectedItem.photoUrl != null
                      //                             ? CachedNetworkImage(
                      //                                 imageUrl:
                      //                                     selectedItem
                      //                                         .photoUrl ??
                      //                                     "",
                      //                                 fit: BoxFit.cover,
                      //                               )
                      //                             : Image.asset(
                      //                                 "assets/default.jpg",
                      //                                 fit: BoxFit.cover,
                      //                               ),
                      //                       ),
                      //                     ),
                      //                     Positioned(
                      //                       top: 2,
                      //                       left: 2,
                      //                       child: Container(
                      //                         padding:
                      //                             const EdgeInsets.symmetric(
                      //                               horizontal: 5,
                      //                               vertical: 1,
                      //                             ),
                      //                         decoration: BoxDecoration(
                      //                           color: kPrimary,
                      //                           borderRadius:
                      //                               BorderRadius.circular(6),
                      //                         ),
                      //                         child: Text(
                      //                           'x${selectedItem.quantity}',
                      //                           style: TextStyle(
                      //                             color: Colors.white,
                      //                             fontSize:
                      //                                 FontSizeConfig.body2(
                      //                                   context,
                      //                                 ),
                      //                           ),
                      //                         ),
                      //                       ),
                      //                     ),
                      //                     Positioned(
                      //                       top: 2,
                      //                       right: 2,
                      //                       child: GestureDetector(
                      //                         onTap: () => clearSelectedItem(
                      //                           selectedItem.id,
                      //                         ),
                      //                         child: Container(
                      //                           padding: const EdgeInsets.all(
                      //                             3,
                      //                           ),
                      //                           decoration: const BoxDecoration(
                      //                             color: Colors.black54,
                      //                             shape: BoxShape.circle,
                      //                           ),
                      //                           child: const Icon(
                      //                             Icons.close,
                      //                             size: 25,
                      //                             color: Colors.white,
                      //                           ),
                      //                         ),
                      //                       ),
                      //                     ),
                      //                     Positioned(
                      //                       left: 0,
                      //                       right: 0,
                      //                       bottom: 0,
                      //                       child: Container(
                      //                         padding:
                      //                             const EdgeInsets.symmetric(
                      //                               vertical: 5,
                      //                               horizontal: 6,
                      //                             ),
                      //                         decoration: BoxDecoration(
                      //                           gradient: LinearGradient(
                      //                             colors: [
                      //                               Colors.black.withOpacity(
                      //                                 0.7,
                      //                               ),
                      //                               Colors.black.withOpacity(
                      //                                 0.4,
                      //                               ),
                      //                             ],
                      //                             begin: Alignment.bottomCenter,
                      //                             end: Alignment.topCenter,
                      //                           ),
                      //                         ),
                      //                         child: Text(
                      //                           selectedItem.name,
                      //                           style: TextStyle(
                      //                             color: Colors.white,
                      //                             fontWeight: FontWeight.w600,
                      //                             fontSize:
                      //                                 FontSizeConfig.body3(
                      //                                   context,
                      //                                 ),
                      //                           ),
                      //                           textAlign: TextAlign.center,
                      //                           maxLines: 2,
                      //                           overflow: TextOverflow.ellipsis,
                      //                         ),
                      //                       ),
                      //                     ),
                      //                   ],
                      //                 ),
                      //               );
                      //             },
                      //           ),
                      //         ),
                      //         const SizedBox(height: 10),
                      //         const Divider(),
                      //         const SizedBox(height: 6),
                      //       ]
                      //     : <Widget>[],

                      // ── Brand chips (horizontal scroll) ──
                      const SizedBox(height: 4),
                      HorizontalFilterChips(
                        title: BrandScreenLocale.brandTitle.getString(context),
                        icon: LucideIcons.tag,
                        isDark: isDark,
                        selectedId: brandId,
                        items: [
                          FilterChipItem(
                            id: null,
                            label: HomeScreenLocale.all.getString(context),
                          ),
                          ...brands.map(
                            (b) => FilterChipItem(
                              id: b.id as int?,
                              label: '${b.name}',
                            ),
                          ),
                        ],
                        onSelected: _onChangedBrand,
                      ),
                      const SizedBox(height: 12),

                      // ── Category chips (horizontal scroll) ──
                      HorizontalFilterChips(
                        title: CategoryScreenLocale.categoryTitle.getString(
                          context,
                        ),
                        icon: LucideIcons.layoutGrid,
                        isDark: isDark,
                        selectedId: categoryId,
                        items: [
                          FilterChipItem(
                            id: null,
                            label: HomeScreenLocale.all.getString(context),
                          ),
                          ...categories.map(
                            (c) => FilterChipItem(
                              id: c.id as int?,
                              label: '${c.title}',
                            ),
                          ),
                        ],
                        onSelected: _onChangedCate,
                      ),
                      const SizedBox(height: 10),

                      Expanded(
                        child: PagedGridView<int, Product>(
                          padding: const EdgeInsets.only(
                            bottom: 100,
                            top: 8,
                            left: 8,
                            right: 8,
                          ),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: Responsive.isDesktop(context)
                                    ? 7
                                    : Responsive.isTablet(context)
                                    ? 5
                                    : 2,
                                mainAxisExtent: Responsive.isDesktop(context)
                                    ? 290
                                    : Responsive.isTablet(context)
                                    ? 275
                                    : 265,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                          state: state,
                          fetchNextPage: fetchNextPage,
                          builderDelegate: PagedChildBuilderDelegate<Product>(
                            itemBuilder: (context, item, index) {
                              return InkWell(
                                onTap: () => _productOntap(voucher, item),
                                child: _ProductCard(
                                  item: item,
                                  isDark: isDark,
                                  isSelected:
                                      voucher?.items.any(
                                        (s) => s.id == item.id,
                                      ) ??
                                      false,
                                  onChanged: (value) =>
                                      _onChangedProduct(value, item),
                                ),
                              );
                            },
                            firstPageProgressIndicatorBuilder: (_) =>
                                Center(child: LoadingWidget()),
                            newPageProgressIndicatorBuilder: (_) =>
                                Center(child: LoadingWidget()),
                            noItemsFoundIndicatorBuilder: (_) => Center(
                              child: Text(
                                HomeScreenLocale.noItemFound.getString(context),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: (voucher?.items.isNotEmpty ?? false)
          ? Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Material(
                color: kHomeGreen,
                borderRadius: BorderRadius.circular(13),
                child: InkWell(
                  onTap: () => _createVoucher(voucher),
                  borderRadius: BorderRadius.circular(13),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 13,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          LucideIcons.shoppingBag,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: const Text(
                                  'View order',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '${voucher!.items.length} items',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xBFFFFFFF),
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          voucher.total.toStringAsFixed(2),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 9),
                        const Icon(
                          LucideIcons.arrowRight,
                          color: Colors.white,
                          size: 19,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

// ─────────────────────────────────────────
// Horizontal Filter Chips (Brand / Category)
// ─────────────────────────────────────────
class FilterChipItem {
  final int? id; // null = "အားလုံး"
  final String label;
  const FilterChipItem({required this.id, required this.label});
}

class HorizontalFilterChips extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<FilterChipItem> items;
  final int? selectedId;
  final ValueChanged<int?> onSelected;
  final bool isDark;

  const HorizontalFilterChips({
    super.key,
    required this.title,
    required this.icon,
    required this.items,
    required this.selectedId,
    required this.onSelected,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(icon, size: 15, color: kPrimary),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: FontSizeConfig.body2(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              final selected = item.id == selectedId;

              return GestureDetector(
                onTap: () => onSelected(item.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? kHomeGreen
                        : (isDark ? kSurfaceDark : Colors.white),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: selected ? kHomeGreen : kHomeInk.withOpacity(.12),
                    ),
                  ),
                  child: Text(
                    item.label,
                    style: TextStyle(
                      fontSize: FontSizeConfig.body2(context),
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? Colors.white
                          : (isDark
                                ? Colors.white70
                                : kHomeInk.withOpacity(.68)),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────
// Product Card
// ─────────────────────────────────────────
class _ProductCard extends StatelessWidget {
  final Product item;
  final bool isDark;
  final bool isSelected;
  final ValueChanged<bool?> onChanged;

  const _ProductCard({
    required this.item,
    required this.isDark,
    required this.isSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: isDark ? kSurfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected ? kHomeGreen : kHomeInk.withOpacity(.10),
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? .28 : .06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Column(
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _productImage(item),
                  if (isSelected) Container(color: kHomeGreen.withOpacity(.12)),
                  if (isSelected)
                    const Positioned(
                      top: 9,
                      right: 9,
                      child: CircleAvatar(
                        radius: 13,
                        backgroundColor: kHomeGreen,
                        child: Icon(Icons.check, size: 16, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: kHomeInk,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Freshly made for you',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: kHomeInk.withOpacity(.48),
                        fontSize: 9,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.price.toStringAsFixed(2),
                          style: const TextStyle(
                            color: kHomeInk,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        InkWell(
                          onTap: () => onChanged(true),
                          borderRadius: BorderRadius.circular(9),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: kHomeSoftGreen,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(
                              LucideIcons.plus,
                              size: 18,
                              color: kHomeGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _productImage(Product item) {
    return item.photoUrl != null
        ? CachedNetworkImage(
            imageUrl: item.photoUrl ?? "",
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            placeholder: (context, url) =>
                Container(color: const Color(0xFFF0E0C3)),
            errorWidget: (context, url, error) => Container(
              color: const Color(0xFFF0E0C3),
              child: const Icon(Icons.image_not_supported_outlined, size: 20),
            ),
          )
        : Image.asset("assets/default.jpg", fit: BoxFit.cover);
  }
}
