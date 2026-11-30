import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/app_text_field_widget.dart';

class AddKitchenIngredientBottomSheet extends StatefulWidget {
  const AddKitchenIngredientBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddKitchenIngredientBottomSheet(),
    );
  }

  @override
  State<AddKitchenIngredientBottomSheet> createState() =>
      _AddKitchenIngredientBottomSheetState();
}

class _AddKitchenIngredientBottomSheetState
    extends State<AddKitchenIngredientBottomSheet> {
  static const List<String> _popularIngredients = [
    'طماطم بلدي',
    'صدور فراخ',
    'بصل أحمر',
    'أرز مصري',
    'بطاطس',
    'زيت ذرة',
  ];
  static const List<String> _units = ['كجم', 'جم', 'قطعة', 'لتر', 'كوب'];
  static const List<String> _locations = [
    'درج الثلاجة',
    'الفريزر',
    'دولاب الخزين',
  ];

  String _selectedIngredient = 'طماطم بلدي';
  String _selectedUnit = 'كجم';
  String _selectedLocation = 'درج الثلاجة';
  double _quantity = 1.5;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.fromSTEB(20.w, 12.h, 20.w, 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag Handle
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

              // Header
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'إضافة مكون لمطبخي',
                      style: AppTextStyles.semiBold20.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const AppSizedBox(height: 12),

              // Search Field
              AppTextFormField(
                hintText: 'طماطم بلدي...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20.sp,
                  color: AppColors.primary,
                ),
              ),
              const AppSizedBox(height: 14),

              // Popular Chips
              Text(
                'مكونات شائعة في المطبخ المصري',
                style: AppTextStyles.semiBold12.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const AppSizedBox(height: 10),
              _SelectableChipsWrap(
                items: _popularIngredients,
                selectedItem: _selectedIngredient,
                showCheckIcon: true,
                onSelected: (val) => setState(() => _selectedIngredient = val),
              ),
              const AppSizedBox(height: 16),

              // Quantity & Unit Card
              Container(
                padding: EdgeInsetsDirectional.all(16.r),
                decoration: _cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'الكمية والوحدة',
                      style: AppTextStyles.semiBold14.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                    const AppSizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _QuantityButton(
                          icon: Icons.add_rounded,
                          isPrimary: true,
                          onTap: () => setState(() => _quantity += 0.5),
                        ),
                        Text(
                          '$_quantity $_selectedUnit',
                          style: AppTextStyles.semiBold24.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                        _QuantityButton(
                          icon: Icons.remove_rounded,
                          isPrimary: false,
                          onTap: () {
                            if (_quantity > 0.5) {
                              setState(() => _quantity -= 0.5);
                            }
                          },
                        ),
                      ],
                    ),
                    const AppSizedBox(height: 14),
                    _SelectableChipsWrap(
                      items: _units,
                      selectedItem: _selectedUnit,
                      onSelected: (val) => setState(() => _selectedUnit = val),
                    ),
                  ],
                ),
              ),
              const AppSizedBox(height: 14),

              // Storage Location & Expiry Card
              Container(
                padding: EdgeInsetsDirectional.all(16.r),
                decoration: _cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'مكان التخزين في البيت',
                      style: AppTextStyles.semiBold14.copyWith(
                        color: AppColors.onSurface,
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
                    Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 14.w,
                        vertical: 11.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'تاريخ الصلاحية (اختياري)',
                            style: AppTextStyles.regular12.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            '٢٨ نوفمبر ٢٠٢٦',
                            style: AppTextStyles.semiBold12.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const AppSizedBox(height: 14),

              // Smart Merge Hint Banner
              Container(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 14.w,
                  vertical: 11.h,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tertiaryFixed.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Text(
                  'موجود بالفعل ٥٠٠ جم طماطم — هيصبح الإجمالي ٢ كجم تلقائياً',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.semiBold12.copyWith(
                    color: AppColors.onTertiaryFixedVariant,
                  ),
                ),
              ),
              const AppSizedBox(height: 16),

              AppButton(
                text: '+ إضافة لمطبخي',
                onPressed: () => Navigator.of(context).pop(),
              ),
              const AppSizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(20.r),
      border: Border.all(
        color: AppColors.outlineVariant.withValues(alpha: 0.45),
      ),
    );
  }
}

class _SelectableChipsWrap extends StatelessWidget {
  const _SelectableChipsWrap({
    required this.items,
    required this.selectedItem,
    required this.onSelected,
    this.showCheckIcon = false,
  });

  final List<String> items;
  final String selectedItem;
  final ValueChanged<String> onSelected;
  final bool showCheckIcon;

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
              color: isSelected
                  ? AppColors.primary
                  : AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(100.r),
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.outlineVariant.withValues(alpha: 0.6),
              ),
            ),
            child: Text(
              showCheckIcon && isSelected ? '$item ✓' : item,
              style: AppTextStyles.semiBold12.copyWith(
                color: isSelected
                    ? AppColors.onPrimary
                    : AppColors.onSurfaceVariant,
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
          color: isPrimary ? AppColors.primary : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Icon(
          icon,
          color: isPrimary ? AppColors.onPrimary : AppColors.primary,
          size: 22.sp,
        ),
      ),
    );
  }
}
