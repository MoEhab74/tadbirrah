import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/meal_history/data/models/meal_log_model.dart';

class MealHistoryCard extends StatelessWidget {
  final MealLogModel log;
  final int familySize;
  final bool hasNote;
  final VoidCallback onViewTap;
  final VoidCallback onDeleteTap;

  const MealHistoryCard({
    super.key,
    required this.log,
    required this.familySize,
    this.hasNote = false,
    required this.onViewTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    final dateBadge = _formatRelativeDate(context, log.cookedAt);
    final isToday = _isSameDay(log.cookedAt, DateTime.now());
    final cost = log.estimatedCostEgp(familySize);

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 10.w, 12.h),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: context.cardBorder),
      ),
      child: Row(
        children: [
          // Title, date badge, and cost/category metadata
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8.w,
                  runSpacing: 4.h,
                  children: [
                    Text(
                      log.recipe.nameAr,
                      style: AppTextStyles.semiBold14.copyWith(
                        color: context.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: isToday
                            ? context.containerSurface
                            : context.softSurface,
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Text(
                        dateBadge,
                        style: AppTextStyles.semiBold12.copyWith(
                          fontSize: 10.sp,
                          color: isToday
                              ? context.accentPrimary
                              : context.textSecondary,
                        ),
                      ),
                    ),
                    if (hasNote)
                      Container(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: 7.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: context.softSurface,
                          borderRadius: BorderRadius.circular(100.r),
                          border: Border.all(
                            color: context.accentPrimary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.sticky_note_2_outlined,
                              size: 11.sp,
                              color: context.accentPrimary,
                            ),
                            const AppSizedBox(width: 3),
                            Text(
                              LocaleKeys.recipeHasNoteBadge.tr(),
                              style: AppTextStyles.semiBold12.copyWith(
                                fontSize: 10.sp,
                                color: context.accentPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const AppSizedBox(height: 5),
                Text(
                  LocaleKeys.mealHistoryCardMeta.tr(
                    namedArgs: {
                      'servings': '$familySize',
                      'cost': '$cost',
                      'category':
                          LocaleKeys.translateCategory(log.recipe.category),
                    },
                  ),
                  style: AppTextStyles.regular12.copyWith(
                    fontSize: 11.sp,
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const AppSizedBox(width: 8),

          // View recipe button
          InkWell(
            onTap: onViewTap,
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: 12.w,
                vertical: 7.h,
              ),
              decoration: BoxDecoration(
                color: context.softSurface,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: context.cardBorder),
              ),
              child: Text(
                LocaleKeys.mealHistoryViewBtn.tr(),
                style: AppTextStyles.semiBold12.copyWith(
                  color: context.accentPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const AppSizedBox(width: 4),

          // Subtle delete icon
          InkWell(
            onTap: onDeleteTap,
            borderRadius: BorderRadius.circular(8.r),
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Icon(
                Icons.close_rounded,
                size: 16.sp,
                color: context.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _formatRelativeDate(BuildContext context, DateTime date) {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));

    if (_isSameDay(date, now)) return LocaleKeys.mealHistoryTodayBadge.tr();
    if (_isSameDay(date, yesterday)) {
      return LocaleKeys.mealHistoryYesterdayBadge.tr();
    }
    return DateFormat('EEEE', context.locale.languageCode).format(date);
  }
}
