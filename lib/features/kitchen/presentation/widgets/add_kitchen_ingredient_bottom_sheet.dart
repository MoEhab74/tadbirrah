import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/functions/animated_snack_bar.dart';
import 'package:tadbirrah/core/functions/normalize_arabic.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/shared/household/data/models/ingredient_model.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/app_text_field_widget.dart';
import 'package:tadbirrah/features/kitchen/presentation/manager/cubit/kitchen_cubit.dart';

class AddKitchenIngredientBottomSheet extends StatefulWidget {
  const AddKitchenIngredientBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    final cubit = context.read<KitchenCubit>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const AddKitchenIngredientBottomSheet(),
      ),
    );
  }

  @override
  State<AddKitchenIngredientBottomSheet> createState() =>
      _AddKitchenIngredientBottomSheetState();
}

class _AddKitchenIngredientBottomSheetState
    extends State<AddKitchenIngredientBottomSheet> {
  static const List<String> _units = ['كيلو', 'جم', 'قطعة', 'لتر', 'علبة'];
  static const List<String> _locations = [
    'درج الثلاجة',
    'الفريزر',
    'دولاب الخزين',
    'المطبخ',
  ];

  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  IngredientModel? _selectedIngredient;
  String _selectedUnit = 'كيلو';
  String _selectedLocation = 'درج الثلاجة';
  double _quantity = 1;
  DateTime? _expiryDate;
  String _query = '';

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _query = value);
    });
  }

  void _onSelectIngredient(IngredientModel ingredient) {
    setState(() {
      _selectedIngredient = ingredient;
      _selectedUnit =
          ingredient.defaultUnit.isNotEmpty ? ingredient.defaultUnit : 'كيلو';
      _quantity = _selectedUnit == 'قطعة' ? 6 : 1;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (picked != null) setState(() => _expiryDate = picked);
  }

  Future<void> _submit() async {
    if (_selectedIngredient == null) {
      AppSnackBar.showError(context, message: 'اختاري مكون من القائمة الأول.');
      return;
    }

    final cubit = context.read<KitchenCubit>();
    final success = await cubit.addOrMergeIngredient(
      ingredient: _selectedIngredient!,
      quantity: _quantity,
      unit: _selectedUnit,
      storageLocation: _selectedLocation,
      expiryDate: _expiryDate,
    );

    if (success && mounted) {
      Navigator.of(context).pop();
      AppSnackBar.showSuccess(
        context,
        message: 'تمت إضافة ${_selectedIngredient!.nameAr} لمطبخك بنجاح!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: BlocBuilder<KitchenCubit, KitchenState>(
        builder: (context, state) {
          final filteredCatalog = _query.trim().isEmpty
              ? state.catalogIngredients.take(8).toList()
              : state.catalogIngredients
                  .where((i) {
                    final normalizedQuery = normalizeArabic(_query);
                    return normalizeArabic(i.nameAr).contains(normalizedQuery) ||
                        normalizeArabic(i.category).contains(normalizedQuery);
                  })
                  .take(12)
                  .toList();

          final existingMatch = _selectedIngredient != null
              ? state.findExistingByIngredientId(_selectedIngredient!.id)
              : null;

          return Container(
            decoration: BoxDecoration(
              color: context.scaffoldBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsetsDirectional.fromSTEB(20.w, 12.h, 20.w, 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: AppColors.outlineVariant,
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                    ),
                  ),
                  const AppSizedBox(height: 16),

                  Row(
                    children: [
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedShoppingBasket01,
                        size: 22.sp,
                        color: context.accentPrimary,
                      ),
                      const AppSizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'إضافة مكون لمطبخي',
                          style: AppTextStyles.semiBold20.copyWith(
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: HugeIcon(
                          icon: HugeIcons.strokeRoundedCancel01,
                          size: 20.sp,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const AppSizedBox(height: 12),

                  AppTextFormField(
                    controller: _searchController,
                    hintText: 'ابحثي عن مكون (طماطم، فراخ، أرز...)',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 20.sp,
                      color: AppColors.primary,
                    ),
                    onChanged: _onSearchChanged,
                  ),
                  const AppSizedBox(height: 14),

                  Text(
                    _query.trim().isEmpty
                        ? 'مكونات شائعة في المطبخ المصري'
                        : 'نتائج البحث',
                    style: AppTextStyles.semiBold12.copyWith(
                      color: context.textSecondary,
                    ),
                  ),
                  const AppSizedBox(height: 10),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: filteredCatalog.map((item) {
                      final isSelected = _selectedIngredient?.id == item.id;
                      return GestureDetector(
                        onTap: () => _onSelectIngredient(item),
                        child: Container(
                          padding: EdgeInsetsDirectional.symmetric(
                            horizontal: 14.w,
                            vertical: 8.h,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : context.cardBg,
                            borderRadius: BorderRadius.circular(100.r),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : context.cardBorder,
                            ),
                          ),
                          child: Text(
                            isSelected ? '${item.nameAr} ✓' : item.nameAr,
                            style: AppTextStyles.semiBold12.copyWith(
                              color: isSelected
                                  ? AppColors.onPrimary
                                  : context.textSecondary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const AppSizedBox(height: 16),

                  // Quantity & Unit Card
                  Container(
                    padding: EdgeInsetsDirectional.all(16.r),
                    decoration: _cardDecoration(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'الكمية والوحدة',
                          style: AppTextStyles.semiBold14.copyWith(
                            color: context.textPrimary,
                          ),
                        ),
                        const AppSizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _QuantityButton(
                              icon: Icons.add_rounded,
                              isPrimary: true,
                              onTap: () => setState(() => _quantity +=
                                  _selectedUnit == 'جم' ? 250 : 0.5),
                            ),
                            Text(
                              '$_quantity $_selectedUnit',
                              style: AppTextStyles.semiBold24.copyWith(
                                color: context.textPrimary,
                              ),
                            ),
                            _QuantityButton(
                              icon: Icons.remove_rounded,
                              isPrimary: false,
                              onTap: () {
                                final step = _selectedUnit == 'جم' ? 250 : 0.5;
                                if (_quantity > step) {
                                  setState(() => _quantity -= step);
                                }
                              },
                            ),
                          ],
                        ),
                        const AppSizedBox(height: 14),
                        _SelectableChipsWrap(
                          items: _units,
                          selectedItem: _selectedUnit,
                          onSelected: (val) =>
                              setState(() => _selectedUnit = val),
                        ),
                      ],
                    ),
                  ),
                  const AppSizedBox(height: 14),

                  // Storage Location & Expiry Card
                  Container(
                    padding: EdgeInsetsDirectional.all(16.r),
                    decoration: _cardDecoration(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'مكان التخزين في البيت',
                          style: AppTextStyles.semiBold14.copyWith(
                            color: context.textPrimary,
                          ),
                        ),
                        const AppSizedBox(height: 12),
                        _SelectableChipsWrap(
                          items: _locations,
                          selectedItem: _selectedLocation,
                          onSelected: (val) =>
                              setState(() => _selectedLocation = val),
                        ),
                        const AppSizedBox(height: 12),
                        GestureDetector(
                          onTap: _pickDate,
                          child: Container(
                            padding: EdgeInsetsDirectional.symmetric(
                              horizontal: 14.w,
                              vertical: 11.h,
                            ),
                            decoration: BoxDecoration(
                              color: context.softSurface,
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'تاريخ الصلاحية (اختياري)',
                                  style: AppTextStyles.regular12.copyWith(
                                    color: context.textSecondary,
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _expiryDate != null
                                          ? '${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}'
                                          : 'اختاري التاريخ',
                                      style: AppTextStyles.semiBold12.copyWith(
                                        color: context.accentPrimary,
                                      ),
                                    ),
                                    if (_expiryDate != null) ...[
                                      const AppSizedBox(width: 6),
                                      GestureDetector(
                                        onTap: () =>
                                            setState(() => _expiryDate = null),
                                        child: Icon(
                                          Icons.close_rounded,
                                          size: 16.sp,
                                          color: context.textSecondary,
                                        ),
                                      ),
                                    ],
                                    const AppSizedBox(width: 6),
                                    HugeIcon(
                                      icon: HugeIcons.strokeRoundedCalendarPlus01,
                                      size: 16.sp,
                                      color: context.accentPrimary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const AppSizedBox(height: 10),
                        Wrap(
                          spacing: 8.w,
                          runSpacing: 8.h,
                          children: [
                            (1, LocaleKeys.kitchenExpiryQuickTomorrow.tr()),
                            (3, LocaleKeys.kitchenExpiryQuick3Days.tr()),
                            (7, LocaleKeys.kitchenExpiryQuick1Week.tr()),
                            (14, LocaleKeys.kitchenExpiryQuick2Weeks.tr()),
                          ].map((preset) {
                            final now = DateTime.now();
                            final target = DateTime(
                              now.year,
                              now.month,
                              now.day,
                            ).add(Duration(days: preset.$1));
                            final isSelected = _expiryDate != null &&
                                _expiryDate!.year == target.year &&
                                _expiryDate!.month == target.month &&
                                _expiryDate!.day == target.day;
                            return GestureDetector(
                              onTap: () => setState(() {
                                _expiryDate = isSelected ? null : target;
                              }),
                              child: Container(
                                padding: EdgeInsetsDirectional.symmetric(
                                  horizontal: 11.w,
                                  vertical: 6.h,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary
                                      : context.softSurface,
                                  borderRadius: BorderRadius.circular(100.r),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : context.cardBorder,
                                  ),
                                ),
                                child: Text(
                                  preset.$2,
                                  style: AppTextStyles.semiBold12.copyWith(
                                    fontSize: 11.sp,
                                    color: isSelected
                                        ? AppColors.onPrimary
                                        : context.textSecondary,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  // Live Smart Merge Banner
                  if (existingMatch != null) ...[
                    const AppSizedBox(height: 14),
                    Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 14.w,
                        vertical: 11.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.tertiaryFixed.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedSparkles,
                            size: 16.sp,
                            color: AppColors.onTertiaryFixedVariant,
                          ),
                          const AppSizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'موجود بالفعل ${existingMatch.formattedQuantity} ${existingMatch.displayName} — هيتم دمج الكمية تلقائياً',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.semiBold12.copyWith(
                                color: AppColors.onTertiaryFixedVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const AppSizedBox(height: 16),

                  AppButton(
                    text: '+ إضافة لمطبخي',
                    isLoading: state.isSubmitting,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  BoxDecoration _cardDecoration(BuildContext context) {
    return BoxDecoration(
      color: context.cardBg,
      borderRadius: BorderRadius.circular(20.r),
      border: Border.all(
        color: context.cardBorder,
      ),
    );
  }
}

class _SelectableChipsWrap extends StatelessWidget {
  const _SelectableChipsWrap({
    required this.items,
    required this.selectedItem,
    required this.onSelected,
  });

  final List<String> items;
  final String selectedItem;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: items.map((item) {
        final isSelected = item == selectedItem;
        return GestureDetector(
          onTap: () => onSelected(item),
          child: Container(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: 14.w,
              vertical: 8.h,
            ),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : context.softSurface,
              borderRadius: BorderRadius.circular(100.r),
              border: Border.all(
                color: isSelected ? AppColors.primary : context.cardBorder,
              ),
            ),
            child: Text(
              item,
              style: AppTextStyles.semiBold12.copyWith(
                color: isSelected
                    ? AppColors.onPrimary
                    : context.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.isPrimary,
    required this.onTap,
  });

  final IconData icon;
  final bool isPrimary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primary : context.softSurface,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Icon(
          icon,
          color: isPrimary ? AppColors.onPrimary : context.accentPrimary,
          size: 22.sp,
        ),
      ),
    );
  }
}
