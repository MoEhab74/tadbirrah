import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tadbirrah/constants/assets.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';

class AuthHeaderWidget extends StatelessWidget {
  const AuthHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const AppSizedBox(height: 16),
        context.isDarkMode
            ? ClipRRect(
                borderRadius: BorderRadius.circular(28.r),
                child: Image.asset(
                  'assets/images/app_logo_dark.png',
                  height: 150.h,
                  width: 150.h,
                  fit: BoxFit.cover,
                ),
              )
            : SvgPicture.asset(
                Assets.assetsIconsAppLogoLight,
                height: 165.h,
                fit: BoxFit.cover,
              ),
        const AppSizedBox(height: 16),
        Text(
          LocaleKeys.authWelcomeTitle.tr(),
          style: AppTextStyles.bold22.copyWith(
            color: context.textPrimary,
          ),
        ),
        const AppSizedBox(height: 8),
        Text(
          LocaleKeys.authWelcomeSubtitle.tr(),
          style: AppTextStyles.medium14.copyWith(
            color: context.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
