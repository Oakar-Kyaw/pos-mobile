import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:pos/api/account.api.dart';
import 'package:pos/api/voucher.api.dart';
import 'package:pos/component/delete-dialog.dart';
import 'package:pos/component/loading-component.dart';
import 'package:pos/component/no-item-found-widget.dart';
import 'package:pos/features/voucher/data/model/voucher-detail.dart';
import 'package:pos/features/voucher/presentation/widgets/voucher-list-component.dart';
import 'package:pos/localization/general-local.dart';
import 'package:pos/localization/voucher-local.dart';
import 'package:pos/riverpod/selected-user.riverpod.dart';
import 'package:pos/riverpod/user.riverpod.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:pos/utils/check-role.dart';
import 'package:pos/utils/responsive.dart';
import 'package:pos/utils/shad-toaster.dart';

class VoucherList extends ConsumerStatefulWidget {
  final int? userId;
  final DateTime? startDate;
  final DateTime? endDate;
  final String searchQuery;
  final ValueChanged<List<VoucherDetailModel>>? onItemsLoaded;
  const VoucherList({
    super.key,
    this.userId,
    this.startDate,
    this.endDate,
    this.searchQuery = '',
    this.onItemsLoaded,
  });

  @override
  ConsumerState<VoucherList> createState() => _VoucherListState();
}

class _VoucherListState extends ConsumerState<VoucherList> {
  late final PagingController<int, VoucherDetailModel> _pagingController;
  final int limit = 20;

  @override
  void initState() {
    super.initState();
    _pagingController = PagingController<int, VoucherDetailModel>(
      getNextPageKey: (state) =>
          state.lastPageIsEmpty ? null : state.nextIntPageKey,
      fetchPage: (pageKey) async {
        final items = await ref
            .read(voucherProvider.notifier)
            .getVouchers(
              page: pageKey,
              limit: limit,
              userId: widget.userId,
              startDate: widget.startDate,
              endDate: widget.endDate,
              search: widget.searchQuery,
            );
        widget.onItemsLoaded?.call(items);
        return items;
      },
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(paymentDataProvider);
    });
  }

  @override
  void didUpdateWidget(covariant VoucherList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId ||
        oldWidget.startDate != widget.startDate ||
        oldWidget.endDate != widget.endDate ||
        oldWidget.searchQuery != widget.searchQuery) {
      _pagingController.refresh();
    }
  }

  @override
  void dispose() {
    super.dispose();
    _pagingController.dispose();
  }

  BoxDecoration getContainerBoxDecoration(bool isDark, Color dividerColor) {
    return BoxDecoration(
      // color: isDark ? kSurfaceDark : kSurfaceLight,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: dividerColor, width: 0.5),
    );
  }

  void _delete(VoucherDetailModel voucher, bool isDark) {
    showDeleteDialog(
      context,
      title: VoucherScreenLocale.deleteVoucher.getString(context),
      isDark: isDark,
      submit: () async {
        //print("delete");
        await ref
            .read(voucherProvider.notifier)
            .deleteVoucher(voucher.id)
            .then((data) {
              if (data) {
                ShowToast(
                  context,
                  description: Text(
                    VoucherScreenLocale.deletedSuccess.getString(context),
                  ),
                );
                context.pop();
                _pagingController.refresh();
              }
            })
            .catchError((err) {
              ShowToast(
                context,
                description: Text(
                  GeneralScreenLocale.somethingWentWrong.getString(context),
                ),
                isError: true,
              );
            });
      },
    );
  }

  Widget getVoucherComponentByRole(
    int index,
    String role,
    Color textColor,
    Color subColor,
    bool isDark,
    VoucherDetailModel voucher,
  ) {
    return (isAdmin(role))
        ? VoucherInvoiceRow(
            index: index,
            textColor: textColor,
            subColor: subColor,
            voucher: voucher,
            onDelete: () => _delete(voucher, isDark),
          )
        : VoucherInvoiceRow(
            index: index,
            textColor: textColor,
            subColor: subColor,
            voucher: voucher,
          );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final textColor = isDark ? kTextDark : kTextLight;
    final subColor = isDark ? kTextSubDark : kTextSubLight;
    final rowHoverColor = isDark
        ? kPrimary.withOpacity(0.06)
        : kPrimary.withOpacity(0.04);

    final user = ref.watch(userStateProvider);

    // Listen to selected user changes and refresh paging controller
    ref.listen<SelectedData?>(selectedDataStateProvider, (prev, next) {
      _pagingController.refresh();
    });

    final crossAxisCount = Responsive.isDesktop(context)
        ? 3
        : Responsive.isTablet(context)
        ? 2
        : 1;

    final mainAxisExtent = Responsive.isDesktop(context)
        ? 125.0
        : Responsive.isTablet(context)
        ? 108.0
        : 100.0;

    return PagingListener(
      controller: _pagingController,
      builder: (context, state, fetchNextPage) => RefreshIndicator(
        onRefresh: () => Future.sync(() => _pagingController.refresh()),
        child: PagedGridView<int, VoucherDetailModel>(
          state: state,
          fetchNextPage: fetchNextPage,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 10,
            mainAxisSpacing: 0,
            mainAxisExtent: mainAxisExtent,
          ),
          builderDelegate: PagedChildBuilderDelegate<VoucherDetailModel>(
            itemBuilder: (context, voucher, index) {
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                splashColor: kPrimary.withOpacity(0.08),
                highlightColor: rowHoverColor,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: getVoucherComponentByRole(
                    index,
                    user!.role,
                    textColor,
                    subColor,
                    isDark,
                    voucher,
                  ),
                ),
              );
            },

            firstPageProgressIndicatorBuilder: (_) => LoadingWidget(),
            newPageProgressIndicatorBuilder: (_) => LoadingWidget(),
            noItemsFoundIndicatorBuilder: (_) =>
                NoItemFoundWidget(subColor: subColor),
          ),
        ),
      ),
    );
  }
}
