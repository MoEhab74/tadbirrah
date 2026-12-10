import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/functions/animated_snack_bar.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/shopping_list/presentation/manager/cubit/shopping_cubit.dart';
import 'package:tadbirrah/features/shopping_list/presentation/widgets/shopping_cost_summary_card.dart';
import 'package:tadbirrah/features/shopping_list/presentation/widgets/shopping_item_tile.dart';

class ShoppingListView extends StatelessWidget {
  const ShoppingListView({super.key});

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final cubit = context.read<ShoppingCubit>();

    return BlocConsumer<ShoppingCubit, ShoppingState>(
      listenWhen: (prev, curr) =>
          (curr.errorMessage != null &&
              prev.errorMessage != curr.errorMessage) ||
          (curr.feedbackMessage != null &&
              prev.feedbackMessage != curr.feedbackMessage),
      listener: (context, state) {
        if (state.errorMessage != null) {
          AppSnackBar.showWarning(context, message: state.errorMessage!);
        } else if (state.feedbackMessage != null) {
          AppSnackBar.showSuccess(context, message: state.feedbackMessage!);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: context.scaffoldBg,
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 16.w, 28.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Calm Top Bar
                  Row(
                    children: [
                      Material(
                        color: context.cardBg,
                        shape: CircleBorder(
                          side: BorderSide(color: context.cardBorder),
                        ),
                        child: InkWell(
                          onTap: () => Navigator.of(context).maybePop(),
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 38.w,
                            height: 38.w,
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 16.sp,
                              color: context.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const AppSizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              LocaleKeys.shoppingTitle.tr(),
                              style: AppTextStyles.semiBold20.copyWith(
                                color: context.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              LocaleKeys.shoppingSubtitle.tr(),
                              style: AppTextStyles.regular12.copyWith(
                                color: context.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (state.totalCount > 0)
                        Container(
                          padding: EdgeInsetsDirectional.symmetric(
                            horizontal: 11.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: context.oliveBadgeBg,
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                          child: Text(
                            LocaleKeys.shoppingCountBadge.tr(
                              namedArgs: {'count': '${state.totalCount}'},
                            ),
                            style: AppTextStyles.semiBold12.copyWith(
                              color: context.oliveBadgeText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    child: Divider(height: 1, color: context.subtleDivider),
                  ),

                  // 2. Empty State OR Summary + Checklist
                  if (state.items.isEmpty)
                    _ShoppingEmptyState()
                  else ...[
                    ShoppingCostSummaryCard(
                      remainingCostEgp: state.remainingCostEgp,
                      checkedCount: state.checkedCount,
                      totalCount: state.totalCount,
                    ),
                    const AppSizedBox(height: 16),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.items.length,
                      separatorBuilder: (_, __) =>
                          const AppSizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = state.items[index];
                        return ShoppingItemTile(
                          item: item,
                          onTap: () => cubit.toggleItem(item.ingredientId),
                          onDelete: () => cubit.removeItem(item.ingredientId),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),

          // 3. Sticky Bottom Button (Move Checked Items to My Kitchen)
          bottomNavigationBar: state.items.isEmpty
              ? null
              : Container(
                  padding:
                      EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 16.w, 16.h),
                  decoration: BoxDecoration(
                    color: context.scaffoldBg.withValues(alpha: 0.96),
                    border: Border(top: BorderSide(color: context.cardBorder)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: AppButton(
                      text: LocaleKeys.shoppingMoveToPantryBtn.tr(),
                      isLoading: state.isMovingToPantry,
                      fontSize: 14.sp,
                      onPressed: () => cubit.moveCheckedToPantry(
                        emptySelectionMessage:
                            LocaleKeys.shoppingSelectFirstError.tr(),
                        successMessageBuilder: (count) =>
                            LocaleKeys.shoppingMovedSuccess.tr(
                          namedArgs: {'count': '$count'},
                        ),
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _ShoppingEmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(top: 56.h, start: 16.w, end: 16.w),
      child: Column(
        children: [
          Container(
            width: 112.w,
            height: 112.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.softSurface,
              border: Border.all(color: context.cardBorder),
            ),
            child: Center(
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedShoppingBasket01,
                size: 42.sp,
                color: AppColors.primary,
              ),
            ),
          ),
          const AppSizedBox(height: 20),
          Text(
            LocaleKeys.shoppingEmptyTitle.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.semiBold20.copyWith(
              color: context.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const AppSizedBox(height: 8),
          Text(
            LocaleKeys.shoppingEmptySubtitle.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.regular14.copyWith(
              color: context.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
