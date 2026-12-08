import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tadbirrah/core/functions/animated_snack_bar.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/routing/app_routes.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/auth/presentation/manager/cubit/auth_cubit.dart';
import 'package:tadbirrah/core/shared/widgets/app_segmented_toggle.dart';
import 'package:tadbirrah/features/auth/presentation/widgets/auth_footer_section_widget.dart';
import 'package:tadbirrah/features/auth/presentation/widgets/auth_header_widget.dart';
import 'package:tadbirrah/features/auth/presentation/widgets/form_container_widget.dart';

class AuthView extends StatelessWidget {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          AppSnackBar.showSuccess(
            context,
            message: state.isSignUp
                ? LocaleKeys.authSignupSuccess.tr()
                : LocaleKeys.authLoginSuccess.tr(),
          );
          context.go(
            state.user.isHouseholdSetupCompleted
                ? AppRoutes.home
                : AppRoutes.householdSetup,
          );
        } else if (state is AuthFailure) {
          AppSnackBar.showError(
            context,
            message: state.errorMessage,
          );
        }
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          body: SafeArea(
            child: Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 16.0.h),
              child: SingleChildScrollView(
                child: AppSizedBox(
                  width: double.infinity,
                  child: BlocBuilder<AuthCubit, AuthState>(
                    buildWhen: (previous, current) =>
                        current is ToggleAuthModeState,
                    builder: (context, state) {
                      final cubit = context.read<AuthCubit>();
                      final isLogin = cubit.isLogin;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const AuthHeaderWidget(),
                          const AppSizedBox(height: 32),
                          AppSegmentedToggle(
                            firstLabel: LocaleKeys.authLoginTab.tr(),
                            secondLabel: LocaleKeys.authRegisterTab.tr(),
                            isFirstSelected: isLogin,
                            onFirstTap: () => cubit.toggleAuthMode(true),
                            onSecondTap: () => cubit.toggleAuthMode(false),
                          ),
                          const AppSizedBox(height: 20),
                          FormContainerWidget(
                            isLogin: isLogin,
                          ),
                          const AppSizedBox(height: 24),
                          AuthFooterSectionWidget(
                            onGooglePressed: () => cubit.signInWithGoogle(),
                          ),
                          const AppSizedBox(height: 16),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
