import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/app_text_field_widget.dart';
import 'package:tadbirrah/features/kitchen/presentation/widgets/add_kitchen_ingredient_bottom_sheet.dart';
import 'package:tadbirrah/features/kitchen/presentation/widgets/cookable_recipes_banner.dart';
import 'package:tadbirrah/features/kitchen/presentation/widgets/kitchen_category_filter_bar.dart';
import 'package:tadbirrah/features/kitchen/presentation/widgets/kitchen_header_section.dart';
import 'package:tadbirrah/features/kitchen/presentation/widgets/kitchen_ingredient_card.dart';

class KitchenView extends StatelessWidget {
  const KitchenView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.fromSTEB(16.w, 14.h, 16.w, 120.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const KitchenHeaderSection(
                familyName: 'بيت عائلة أحمد',
                totalItemsCount: 14,
              ),
              // const AppSizedBox(height: 16),
              // const SmartKitchenTipCard(),
              const AppSizedBox(height: 16),
              AppTextFormField(
                hintText: 'دور على مكون، خزين، أو نوع...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20.sp,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const AppSizedBox(height: 12),
              const KitchenCategoryFilterBar(),
              const AppSizedBox(height: 16),
              AppButton(
                text: 'إضافة مكون جديد للمطبخ',
                icon: HugeIcons.strokeRoundedAddCircle,
                onPressed: () => AddKitchenIngredientBottomSheet.show(context),
              ),
              const AppSizedBox(height: 6),
              Text(
                'اختاري من قائمة المكونات المعتمدة - لا تكرار للأصناف',
                textAlign: TextAlign.center,
                style: AppTextStyles.regular12.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const AppSizedBox(height: 18),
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
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 4,
                separatorBuilder: (_, __) => const AppSizedBox(height: 10),
                itemBuilder: (context, index) {
                  return const KitchenIngredientCard(
                    name: 'طماطم بلدي',
                    category: 'خضار',
                    storageLocation: 'درج الثلاجة',
                    quantityText: '1.5 كجم',
                    emoji: '🍅',
                  );
                },
              ),
              const AppSizedBox(height: 18),
              CookableRecipesBanner(
                cookableRecipesCount: 6,
                onShowRecipesTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
