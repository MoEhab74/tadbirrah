import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/app_text_field_widget.dart';
import 'package:tadbirrah/features/household_setup/data/models/ingredient_model.dart';
import 'package:tadbirrah/features/household_setup/presentation/manager/cubit/household_setup_cubit.dart';

class IngredientsSearchBottomSheet extends StatefulWidget {
  const IngredientsSearchBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    final cubit = context.read<HouseholdSetupCubit>();
    if (cubit.state.allIngredients.isEmpty &&
        !cubit.state.isLoadingIngredients) {
      cubit.loadIngredients();
    }

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const IngredientsSearchBottomSheet(),
      ),
    );
  }

  @override
  State<IngredientsSearchBottomSheet> createState() =>
      _IngredientsSearchBottomSheetState();
}

class _IngredientsSearchBottomSheetState
    extends State<IngredientsSearchBottomSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _normalizeArabic(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '')
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');
  }

  Map<String, List<IngredientModel>> _groupIngredients(
    List<IngredientModel> ingredients,
  ) {
    final normalizedQuery = _normalizeArabic(_query);
    final filtered = normalizedQuery.isEmpty
        ? ingredients
        : ingredients.where((item) {
            final name = _normalizeArabic(item.nameAr);
            final category = _normalizeArabic(item.category);
            return name.contains(normalizedQuery) ||
                category.contains(normalizedQuery);
          }).toList();

    final grouped = <String, List<IngredientModel>>{};
    for (final item in filtered) {
      final key = item.category.trim().isEmpty ? 'أخرى' : item.category.trim();
      grouped.putIfAbsent(key, () => []).add(item);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        height: 0.78.sh,
        decoration: BoxDecoration(
          color: isDark ? AppColors.backgroundDark : AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          children: [
            const AppSizedBox(height: 12),
            // Drag Handle
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.outlineVariant,
                borderRadius: BorderRadius.circular(100.r),
              ),
            ),
            const AppSizedBox(height: 16),

            // Header + Selected Count Badge
            Padding(
              padding: EdgeInsetsDirectional.symmetric(horizontal: 20.w),
              child: BlocSelector<HouseholdSetupCubit, HouseholdSetupState, int>(
                selector: (state) => state.dislikedIngredientIds.length,
                builder: (context, selectedCount) {
                  return Row(
                    children: [
                      Expanded(
                        child: Text(
                          'اختر المكونات اللي مش بتحبوها',
                          style: AppTextStyles.semiBold16.copyWith(
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.onSurface,
                          ),
                        ),
                      ),
                      if (selectedCount > 0)
                        Container(
                          padding: EdgeInsetsDirectional.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.errorContainer
                                .withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                          child: Text(
                            '$selectedCount محدد',
                            style: AppTextStyles.semiBold12.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            const AppSizedBox(height: 14),

            // Search Input
            Padding(
              padding: EdgeInsetsDirectional.symmetric(horizontal: 20.w),
              child: AppTextFormField(
                controller: _searchController,
                hintText: 'ابحث عن مكون (مثلاً: بامية، كبدة، ثوم...)',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20.sp,
                  color: AppColors.onSurfaceVariant,
                ),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18.sp,
                          color: AppColors.onSurfaceVariant,
                        ),
                      )
                    : null,
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            const AppSizedBox(height: 14),

            // Ingredients List
            Expanded(
              child: BlocBuilder<HouseholdSetupCubit, HouseholdSetupState>(
                buildWhen: (previous, current) =>
                    previous.allIngredients != current.allIngredients ||
                    previous.dislikedIngredientIds !=
                        current.dislikedIngredientIds ||
                    previous.isLoadingIngredients !=
                        current.isLoadingIngredients,
                builder: (context, state) {
                  if (state.isLoadingIngredients &&
                      state.allIngredients.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    );
                  }

                  final grouped = _groupIngredients(state.allIngredients);
                  if (grouped.isEmpty) {
                    return Center(
                      child: Padding(
                        padding:
                            EdgeInsetsDirectional.symmetric(horizontal: 24.w),
                        child: Text(
                          _query.trim().isEmpty
                              ? 'لا توجد مكونات متاحة حالياً.'
                              : 'مفيش مكون بالاسم ده، جرب كلمة تانية.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.regular14.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }

                  final cubit = context.read<HouseholdSetupCubit>();
                  final entries = grouped.entries.toList();

                  return ListView.separated(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      20.w,
                      4.h,
                      20.w,
                      16.h,
                    ),
                    itemCount: entries.length,
                    separatorBuilder: (_, __) => const AppSizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final category = entries[index].key;
                      final items = entries[index].value;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            category,
                            style: AppTextStyles.semiBold12.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          const AppSizedBox(height: 8),
                          Wrap(
                            spacing: 8.w,
                            runSpacing: 8.h,
                            children: items.map((ingredient) {
                              final isSelected = state.dislikedIngredientIds
                                  .contains(ingredient.id);
                              return GestureDetector(
                                onTap: () => cubit
                                    .toggleDislikedIngredient(ingredient.id),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: EdgeInsetsDirectional.symmetric(
                                    horizontal: 14.w,
                                    vertical: 9.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.errorContainer
                                            .withValues(alpha: 0.6)
                                        : isDark
                                            ? AppColors.surfaceDark
                                            : AppColors.surfaceContainerLowest,
                                    borderRadius: BorderRadius.circular(24.r),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.error
                                              .withValues(alpha: 0.6)
                                          : AppColors.outlineVariant,
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isSelected
                                            ? Icons.close_rounded
                                            : Icons.add_rounded,
                                        size: 14.sp,
                                        color: isSelected
                                            ? AppColors.error
                                            : AppColors.onSurfaceVariant,
                                      ),
                                      const AppSizedBox(width: 6),
                                      Text(
                                        ingredient.nameAr,
                                        style: AppTextStyles.semiBold12.copyWith(
                                          color: isSelected
                                              ? AppColors.error
                                              : isDark
                                                  ? AppColors.textPrimaryDark
                                                  : AppColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),

            // Bottom Done CTA
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                20.w,
                10.h,
                20.w,
                bottomPadding + 16.h,
              ),
              child: AppButton(
                text: 'تم',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
