import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pinput/pinput.dart';
import 'package:tadbirrah/core/functions/animated_snack_bar.dart';
import 'package:tadbirrah/core/functions/validate_auth_fields.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/app_text_field_widget.dart';
import 'package:tadbirrah/features/auth/presentation/manager/cubit/forgot_password_cubit.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _emailFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleBack(ForgotPasswordState state, ForgotPasswordCubit cubit) {
    if (state.step > 1) {
      cubit.goToStep(state.step - 1);
    } else {
      context.pop();
    }
  }

  void _onSendOtp(ForgotPasswordCubit cubit) {
    if (_emailFormKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      _otpController.clear();
      cubit.sendOtp(
        email: _emailController.text.trim(),
        sentMessage: LocaleKeys.authResetCodeSentSuccess.tr(),
      );
    }
  }

  void _onVerifyOtp(ForgotPasswordCubit cubit, [String? pin]) {
    final code = (pin ?? _otpController.text).trim();
    if (code.length < 6) {
      AppSnackBar.showWarning(
        context,
        message: LocaleKeys.authResetOtpIncompleteError.tr(),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    cubit.verifyOtp(
      token: code,
      verifiedMessage: LocaleKeys.authResetCodeVerifiedSuccess.tr(),
    );
  }

  void _onSavePassword(ForgotPasswordCubit cubit) {
    if (_passwordFormKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      cubit.updatePassword(
        newPassword: _passwordController.text,
        successMessage: LocaleKeys.authResetPasswordUpdatedSuccess.tr(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final cubit = context.read<ForgotPasswordCubit>();

    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listenWhen: (prev, curr) =>
          curr.isCompleted != prev.isCompleted ||
          (curr.errorMessage != null &&
              curr.errorMessage != prev.errorMessage) ||
          (curr.feedbackMessage != null &&
              curr.feedbackMessage != prev.feedbackMessage),
      listener: (context, state) {
        if (state.errorMessage != null) {
          AppSnackBar.showError(context, message: state.errorMessage!);
        } else if (state.feedbackMessage != null) {
          AppSnackBar.showSuccess(context, message: state.feedbackMessage!);
        }

        if (state.isCompleted && context.mounted) {
          context.pop();
        }
      },
      builder: (context, state) {
        final progress = state.step / 3.0;

        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            backgroundColor: context.scaffoldBg,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsetsDirectional.fromSTEB(18.w, 14.h, 18.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Calm Top Bar (Back + Step Pill)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Material(
                          color: context.cardBg,
                          shape: CircleBorder(
                            side: BorderSide(color: context.cardBorder),
                          ),
                          child: InkWell(
                            onTap: () => _handleBack(state, cubit),
                            customBorder: const CircleBorder(),
                            child: SizedBox(
                              width: 40.w,
                              height: 40.w,
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 16.sp,
                                color: context.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        Container(
                          padding: EdgeInsetsDirectional.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: context.oliveBadgeBg,
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                          child: Text(
                            LocaleKeys.authResetStepBadge.tr(
                              namedArgs: {'step': '${state.step}'},
                            ),
                            style: AppTextStyles.semiBold12.copyWith(
                              color: context.oliveBadgeText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const AppSizedBox(height: 16),

                    // 2. Thin Animated Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(100.r),
                      child: Container(
                        height: 6.h,
                        color: context.softSurface,
                        alignment: AlignmentDirectional.centerStart,
                        child: AnimatedFractionallySizedBox(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          widthFactor: progress,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(100.r),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const AppSizedBox(height: 24),

                    // 3. Step Content
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: switch (state.step) {
                        1 => _buildEmailStep(context, state, cubit),
                        2 => _buildOtpStep(context, state, cubit),
                        _ => _buildNewPasswordStep(context, state, cubit),
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildIconBadge(
    BuildContext context, {
    required List<List<dynamic>> icon,
    required Color bgColor,
    required Color iconColor,
  }) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        width: 56.w,
        height: 56.w,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Center(
          child: HugeIcon(
            icon: icon,
            size: 26.sp,
            color: iconColor,
          ),
        ),
      ),
    );
  }

  Widget _buildEmailStep(
    BuildContext context,
    ForgotPasswordState state,
    ForgotPasswordCubit cubit,
  ) {
    return Form(
      key: _emailFormKey,
      child: Column(
        key: const ValueKey('forgot_step_1'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildIconBadge(
            context,
            icon: HugeIcons.strokeRoundedKey01,
            bgColor: context.isDarkMode
                ? AppColors.primary.withValues(alpha: 0.22)
                : AppColors.primaryFixed,
            iconColor: context.accentPrimary,
          ),
          const AppSizedBox(height: 16),
          Text(
            LocaleKeys.authResetEmailTitle.tr(),
            style: AppTextStyles.semiBold24.copyWith(
              color: context.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const AppSizedBox(height: 6),
          Text(
            LocaleKeys.authResetEmailSubtitle.tr(),
            style: AppTextStyles.regular14.copyWith(
              color: context.textSecondary,
              height: 1.55,
            ),
          ),
          const AppSizedBox(height: 24),
          Container(
            padding: EdgeInsetsDirectional.all(18.r),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(22.r),
              border: Border.all(color: context.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  LocaleKeys.authEmailLabel.tr(),
                  style: AppTextStyles.semiBold12.copyWith(
                    color: context.textSecondary,
                  ),
                ),
                const AppSizedBox(height: 8),
                AppTextFormField(
                  controller: _emailController,
                  hintText: 'ahmed.family@email.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: ValidateAuthFields.validateEmail,
                ),
                const AppSizedBox(height: 18),
                AppButton(
                  text: LocaleKeys.authResetSendCodeCta.tr(),
                  isLoading: state.isLoading,
                  onPressed: () => _onSendOtp(cubit),
                ),
              ],
            ),
          ),
          const AppSizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                LocaleKeys.authResetRememberedPrompt.tr(),
                style: AppTextStyles.regular12.copyWith(
                  color: context.textSecondary,
                ),
              ),
              TextButton(
                onPressed: () => context.pop(),
                child: Text(
                  LocaleKeys.authResetBackToLogin.tr(),
                  style: AppTextStyles.semiBold12.copyWith(
                    color: context.accentPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOtpStep(
    BuildContext context,
    ForgotPasswordState state,
    ForgotPasswordCubit cubit,
  ) {
    final defaultPinTheme = PinTheme(
      width: 46.w,
      height: 54.h,
      textStyle: AppTextStyles.semiBold20.copyWith(
        color: context.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      decoration: BoxDecoration(
        color: context.scaffoldBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: context.cardBorder, width: 1.4),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: AppColors.primary, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.16),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        color: context.softSurface,
        border: Border.all(color: context.accentSecondary, width: 1.4),
      ),
    );

    return Column(
      key: const ValueKey('forgot_step_2'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildIconBadge(
          context,
          icon: HugeIcons.strokeRoundedMailOpen,
          bgColor: context.oliveBadgeBg,
          iconColor: context.oliveBadgeText,
        ),
        const AppSizedBox(height: 16),
        Text(
          LocaleKeys.authResetOtpTitle.tr(),
          style: AppTextStyles.semiBold24.copyWith(
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const AppSizedBox(height: 6),
        Text(
          LocaleKeys.authResetOtpSubtitle.tr(
            namedArgs: {'email': state.email},
          ),
          style: AppTextStyles.regular14.copyWith(
            color: context.textSecondary,
            height: 1.55,
          ),
        ),
        const AppSizedBox(height: 24),
        Container(
          padding: EdgeInsetsDirectional.all(18.r),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(color: context.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                LocaleKeys.authResetOtpLabel.tr(),
                style: AppTextStyles.semiBold12.copyWith(
                  color: context.textSecondary,
                ),
              ),
              const AppSizedBox(height: 14),
              Center(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Pinput(
                    length: 6,
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    defaultPinTheme: defaultPinTheme,
                    focusedPinTheme: focusedPinTheme,
                    submittedPinTheme: submittedPinTheme,
                    separatorBuilder: (_) => SizedBox(width: 6.w),
                    onCompleted: (pin) => _onVerifyOtp(cubit, pin),
                  ),
                ),
              ),
              const AppSizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    LocaleKeys.authResetResendHint.tr(),
                    style: AppTextStyles.regular12.copyWith(
                      color: context.textSecondary,
                    ),
                  ),
                  TextButton(
                    onPressed: state.canResend
                        ? () => cubit.resendOtp(
                              sentMessage:
                                  LocaleKeys.authResetCodeSentSuccess.tr(),
                            )
                        : null,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      state.resendSeconds > 0
                          ? LocaleKeys.authResetResendCountdown.tr(
                              namedArgs: {'seconds': '${state.resendSeconds}'},
                            )
                          : LocaleKeys.authResetResendCta.tr(),
                      style: AppTextStyles.semiBold12.copyWith(
                        color: state.canResend
                            ? context.accentPrimary
                            : context.textSecondary.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ],
              ),
              const AppSizedBox(height: 18),
              AppButton(
                text: LocaleKeys.authResetVerifyCta.tr(),
                isLoading: state.isLoading,
                onPressed: () => _onVerifyOtp(cubit),
              ),
            ],
          ),
        ),
        const AppSizedBox(height: 14),
        Center(
          child: TextButton(
            onPressed: () => cubit.goToStep(1),
            child: Text(
              LocaleKeys.authResetChangeEmail.tr(),
              style: AppTextStyles.semiBold12.copyWith(
                color: context.textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNewPasswordStep(
    BuildContext context,
    ForgotPasswordState state,
    ForgotPasswordCubit cubit,
  ) {
    return Form(
      key: _passwordFormKey,
      child: Column(
        key: const ValueKey('forgot_step_3'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildIconBadge(
            context,
            icon: HugeIcons.strokeRoundedSecurityCheck,
            bgColor: context.oliveBadgeBg,
            iconColor: context.oliveBadgeText,
          ),
          const AppSizedBox(height: 16),
          Text(
            LocaleKeys.authResetNewPassTitle.tr(),
            style: AppTextStyles.semiBold24.copyWith(
              color: context.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const AppSizedBox(height: 6),
          Text(
            LocaleKeys.authResetNewPassSubtitle.tr(),
            style: AppTextStyles.regular14.copyWith(
              color: context.textSecondary,
              height: 1.55,
            ),
          ),
          const AppSizedBox(height: 24),
          Container(
            padding: EdgeInsetsDirectional.all(18.r),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(22.r),
              border: Border.all(color: context.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  LocaleKeys.authResetNewPassLabel.tr(),
                  style: AppTextStyles.semiBold12.copyWith(
                    color: context.textSecondary,
                  ),
                ),
                const AppSizedBox(height: 8),
                AppTextFormField(
                  controller: _passwordController,
                  hintText: '••••••••••',
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: context.textSecondary,
                    ),
                  ),
                  validator: ValidateAuthFields.validatePassword,
                ),
                const AppSizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 14.sp,
                      color: context.oliveBadgeText,
                    ),
                    const AppSizedBox(width: 6),
                    Text(
                      LocaleKeys.authResetPassRule.tr(),
                      style: AppTextStyles.regular12.copyWith(
                        color: context.oliveBadgeText,
                      ),
                    ),
                  ],
                ),
                const AppSizedBox(height: 16),
                Text(
                  LocaleKeys.authConfirmPasswordLabel.tr(),
                  style: AppTextStyles.semiBold12.copyWith(
                    color: context.textSecondary,
                  ),
                ),
                const AppSizedBox(height: 8),
                AppTextFormField(
                  controller: _confirmPasswordController,
                  hintText: '••••••••••',
                  obscureText: _obscureConfirmPassword,
                  suffixIcon: IconButton(
                    onPressed: () => setState(
                      () => _obscureConfirmPassword = !_obscureConfirmPassword,
                    ),
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: context.textSecondary,
                    ),
                  ),
                  validator: (value) => ValidateAuthFields.validateConfirmPassword(
                    value,
                    _passwordController.text,
                  ),
                ),
                const AppSizedBox(height: 20),
                AppButton(
                  text: LocaleKeys.authResetSavePassCta.tr(),
                  isLoading: state.isLoading,
                  onPressed: () => _onSavePassword(cubit),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
