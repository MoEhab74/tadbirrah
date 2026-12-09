import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class FamilyTopBar extends StatelessWidget {
  const FamilyTopBar({
    super.key,
    required this.familyName,
    this.onNotificationsTap,
  });

  final String familyName;
  final VoidCallback? onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Row(
      children: [
        Container(
          width: 42.w,
          height: 42.w,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: context.isDarkMode ? context.softSurface : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: context.cardBorder,
            ),
          ),
          child: ClipOval(
            child: Image.asset(
              context.isDarkMode
                  ? 'assets/images/app_logo_dark.png'
                  : 'assets/images/app_logo_light.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
        const AppSizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LocaleKeys.topBarWelcome.tr(),
                style: AppTextStyles.semiBold12.copyWith(
                  color: context.accentSecondary,
                ),
              ),
              Text(
                familyName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.semiBold16.copyWith(
                  color: context.textPrimary,
                ),
              ),
            ],
          ),
        ),
        InkWell(
          onTap: onNotificationsTap,
          borderRadius: BorderRadius.circular(100.r),
          child: Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: context.cardBg,
              shape: BoxShape.circle,
              border: Border.all(
                color: context.cardBorder,
              ),
            ),
            child: Center(
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedNotification02,
                size: 20.sp,
                color: context.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
