import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/widgets/app_shimmer.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class FamilyLoadingSkeleton extends StatelessWidget {
  const FamilyLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        children: [
          Container(
            height: 86.h,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20.r),
            ),
          ),
          const AppSizedBox(height: 14),
          Container(
            height: 100.h,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20.r),
            ),
          ),
          const AppSizedBox(height: 12),
          Container(
            height: 100.h,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20.r),
            ),
          ),
        ],
      ),
    );
  }
}