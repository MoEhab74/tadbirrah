import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/functions/normalize_arabic.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/shared/household/data/models/ingredient_model.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/app_text_field_widget.dart';

class EditDislikedIngredientsBottomSheet extends StatefulWidget {
  const EditDislikedIngredientsBottomSheet({
    super.key,
    required this.allIngredients,
    required this.initialSelectedIds,
    required this.onSave,
  });

  final List<IngredientModel> allIngredients;
  final List<String> initialSelectedIds;
  final ValueChanged<List<String>> onSave;

  static Future<void> show(
    BuildContext context, {
    required List<IngredientModel> allIngredients,
    required List<String> initialSelectedIds,
    required ValueChanged<List<String>> onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditDislikedIngredientsBottomSheet(
        allIngredients: allIngredients,
        initialSelectedIds: initialSelectedIds,
        onSave: onSave,
      ),
    );
  }

  @override
  State<EditDislikedIngredientsBottomSheet> createState() =>
      _EditDislikedIngredientsBottomSheetState();
}

class _EditDislikedIngredientsBottomSheetState
    extends State<EditDislikedIngredientsBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _queryNotifier = ValueNotifier<String>('');
  late final ValueNotifier<Set<String>> _selectedIdsNotifier;

  @override
  void initState() {
    super.initState();
    _selectedIdsNotifier = ValueNotifier<Set<String>>(
      widget.initialSelectedIds.toSet(),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _queryNotifier.dispose();
    _selectedIdsNotifier.dispose();
    super.dispose();
  }

  Map<String, List<IngredientModel>> _groupIngredients(String query) {
    final normalizedQuery = normalizeArabic(query);
    final filtered = normalizedQuery.isEmpty
        ? widget.allIngredients
        : widget.allIngredients.where((item) {
            final name = normalizeArabic(item.nameAr);
            final category = normalizeArabic(item.category);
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

  void _toggleIngredient(String id) {
    final updated = Set<String>.from(_selectedIdsNotifier.value);
    if (updated.contains(id)) {
      updated.remove(id);
    } else {
      updated.add(id);
    }
    _selectedIdsNotifier.value = updated;
  }

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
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
              child: ValueListenableBuilder<Set<String>>(
                valueListenable: _selectedIdsNotifier,
                builder: (context, selectedIds, _) {
                  return Row(
                    children: [
                      Expanded(
                        child: Text(
                          LocaleKeys.familyDislikedTitle.tr(),
                          style: AppTextStyles.semiBold16.copyWith(
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.onSurface,
                          ),
                        ),
                      ),
                      if (selectedIds.isNotEmpty)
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
                            LocaleKeys.familySelectedCount.tr(
                              namedArgs: {'count': '${selectedIds.length}'},
                            ),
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
              child: ValueListenableBuilder<String>(
                valueListenable: _queryNotifier,
                builder: (context, query, _) {
                  return AppTextFormField(
                    controller: _searchController,
                    hintText: LocaleKeys.familySearchIngredientHint.tr(),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 20.sp,
                      color: AppColors.onSurfaceVariant,
                    ),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              _queryNotifier.value = '';
                            },
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18.sp,
                              color: AppColors.onSurfaceVariant,
                            ),
                          )
                        : null,
                    onChanged: (value) => _queryNotifier.value = value,
                  );
                },
              ),
            ),
            const AppSizedBox(height: 14),

            // Grouped Ingredients List
            Expanded(
              child: ValueListenableBuilder<String>(
                valueListenable: _queryNotifier,
                builder: (context, query, _) {
                  final grouped = _groupIngredients(query);
                  if (grouped.isEmpty) {
                    return Center(
                      child: Text(
                        LocaleKeys.familyNoMatchingIngredients.tr(),
                        style: AppTextStyles.regular14.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    );
                  }

                  final entries = grouped.entries.toList();
                  return ValueListenableBuilder<Set<String>>(
                    valueListenable: _selectedIdsNotifier,
                    builder: (context, selectedIds, _) {
                      return ListView.separated(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          20.w,
                          4.h,
                          20.w,
                          16.h,
                        ),
                        itemCount: entries.length,
                        separatorBuilder: (_, __) =>
                            const AppSizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final entry = entries[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.key,
                                style: AppTextStyles.semiBold14.copyWith(
                                  color: AppColors.secondary,
                                ),
                              ),
                              const AppSizedBox(height: 8),
                              Wrap(
                                spacing: 8.w,
                                runSpacing: 8.h,
                                children: entry.value.map((ingredient) {
                                  final isSelected =
                                      selectedIds.contains(ingredient.id);
                                  return InkWell(
                                    onTap: () =>
                                        _toggleIngredient(ingredient.id),
                                    borderRadius: BorderRadius.circular(100.r),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 160),
                                      padding: EdgeInsetsDirectional.symmetric(
                                        horizontal: 14.w,
                                        vertical: 7.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? (isDark
                                                ? AppColors.error
                                                    .withValues(alpha: 0.28)
                                                : AppColors.errorContainer
                                                    .withValues(alpha: 0.65))
                                            : context.cardBg,
                                        borderRadius:
                                            BorderRadius.circular(100.r),
                                        border: Border.all(
                                          color: isSelected
                                              ? (isDark
                                                  ? AppColors.errorContainer
                                                      .withValues(alpha: 0.65)
                                                  : AppColors.error
                                                      .withValues(alpha: 0.45))
                                              : context.cardBorder,
                                        ),
                                      ),
                                      child: Text(
                                        ingredient.nameAr,
                                        style: AppTextStyles.semiBold12
                                            .copyWith(
                                          color: isSelected
                                              ? (isDark
                                                  ? AppColors.errorContainer
                                                  : AppColors.error)
                                              : context.textSecondary,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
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
                  );
                },
              ),
            ),

            // Save Action Button
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                20.w,
                10.h,
                20.w,
                16.h + bottomPadding,
              ),
              child: AppButton(
                text: LocaleKeys.familySaveChanges.tr(),
                height: 50,
                onPressed: () {
                  final updatedIds = _selectedIdsNotifier.value.toList();
                  Navigator.of(context).pop();
                  widget.onSave(updatedIds);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
