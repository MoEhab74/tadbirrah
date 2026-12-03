import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/functions/animated_snack_bar.dart';
import 'package:tadbirrah/core/shared/household/cubit/household_cubit.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_shimmer.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/app_text_field_widget.dart';
import 'package:tadbirrah/features/kitchen/presentation/manager/cubit/kitchen_cubit.dart';
import 'package:tadbirrah/features/kitchen/presentation/widgets/add_kitchen_ingredient_bottom_sheet.dart';
import 'package:tadbirrah/features/kitchen/presentation/widgets/kitchen_category_filter_bar.dart';
import 'package:tadbirrah/features/kitchen/presentation/widgets/kitchen_header_section.dart';
import 'package:tadbirrah/features/kitchen/presentation/widgets/kitchen_ingredient_card.dart';

class KitchenView extends StatelessWidget {
  const KitchenView({super.key});

  List<List<dynamic>> _iconForCategory(String category) {
    switch (category) {
      case 'خضار':
        return HugeIcons.strokeRoundedCarrot;
      case 'دواجن':
        return HugeIcons.strokeRoundedDish01;
      case 'لحوم':
        return HugeIcons.strokeRoundedSteak;
      case 'أسماك':
        return HugeIcons.strokeRoundedFishFood;
      case 'ألبان وبيض':
        return HugeIcons.strokeRoundedDish02;
      case 'أساسيات وبقوليات':
        return HugeIcons.strokeRoundedSpaghetti;
      case 'مخبوزات':
        return HugeIcons.strokeRoundedBread01;
      case 'زيوت وصلصات':
        return HugeIcons.strokeRoundedSoup;
      case 'توابل':
        return HugeIcons.strokeRoundedSprout;
      default:
        return HugeIcons.strokeRoundedShoppingBasket01;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<KitchenCubit>();
    final familyName =
        context.watch<HouseholdCubit>().state.household?.name ?? 'بيتنا';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<KitchenCubit, KitchenState>(
          listenWhen: (prev, curr) =>
              curr.errorMessage != null &&
              prev.errorMessage != curr.errorMessage,
          listener: (context, state) {
            if (state.errorMessage != null) {
              AppSnackBar.showError(context, message: state.errorMessage!);
            }
          },
          builder: (context, state) {
            final items = state.filteredItems;

            return RefreshIndicator(
              onRefresh: cubit.loadKitchenData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding:
                    EdgeInsetsDirectional.fromSTEB(16.w, 14.h, 16.w, 120.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    KitchenHeaderSection(
                      familyName: familyName,
                      totalItemsCount: state.pantryItems.length,
                      onAddTap: () =>
                          AddKitchenIngredientBottomSheet.show(context),
                    ),
                    const AppSizedBox(height: 14),
                    AppTextFormField(
                      hintText: 'دوري على مكون، خزين، أو نوع...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 20.sp,
                        color: AppColors.onSurfaceVariant,
                      ),
                      onChanged: cubit.updateSearch,
                    ),
                    const AppSizedBox(height: 12),
                    KitchenCategoryFilterBar(
                      categoryCounts: state.categoryCounts,
                      selectedCategory: state.selectedCategory,
                      onSelected: cubit.selectCategory,
                    ),
                    const AppSizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'المكونات المسجلة حالياً',
                          style: AppTextStyles.semiBold14.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                        Text(
                          'مرتبة حسب الموقع',
                          style: AppTextStyles.semiBold12.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const AppSizedBox(height: 12),
                    if (state.status == KitchenStatus.loading &&
                        state.pantryItems.isEmpty)
                      const KitchenListSkeleton()
                    else if (items.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 28.h),
                        child: Column(
                          children: [
                            HugeIcon(
                              icon: HugeIcons.strokeRoundedShoppingBasket01,
                              size: 32.sp,
                              color: AppColors.outline,
                            ),
                            const AppSizedBox(height: 8),
                            Text(
                              'مطبخك فاضي حالياً — ابدئي بإضافة أول مكون',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.semiBold14.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        separatorBuilder: (_, __) =>
                            const AppSizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return KitchenIngredientCard(
                            name: item.displayName,
                            category: item.category,
                            storageLocation: item.storageLocation,
                            quantityText: item.formattedQuantity,
                            icon: _iconForCategory(item.category),
                            onIncrement: () => cubit.incrementQuantity(item),
                            onDecrement: () => cubit.decrementQuantity(item),
                            onDelete: () {
                              cubit.deleteItem(item.id);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    behavior: SnackBarBehavior.floating,
                                    margin: EdgeInsetsDirectional.fromSTEB(
                                      16.w,
                                      0,
                                      16.w,
                                      90.h,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    content: Text(
                                      'تم حذف "${item.displayName}" من مطبخك',
                                      style: AppTextStyles.semiBold12.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                    action: SnackBarAction(
                                      label: 'تراجع',
                                      textColor: AppColors.primaryFixedDim,
                                      onPressed: () =>
                                          cubit.restoreDeletedItem(item),
                                    ),
                                  ),
                                );
                            },
                          );
                        },
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
