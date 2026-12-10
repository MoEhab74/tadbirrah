import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tadbirrah/core/functions/validate_auth_fields.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/routing/app_routes.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/app_text_field_widget.dart';
import 'package:tadbirrah/features/auth/presentation/manager/cubit/auth_cubit.dart';

class LoginFormWidget extends StatefulWidget {
  const LoginFormWidget({super.key});

  @override
  State<LoginFormWidget> createState() => _LoginFormWidgetState();
}

class _LoginFormWidgetState extends State<LoginFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      debugPrint('Logging in...');
      context.read<AuthCubit>().login(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
      debugPrint('User has marked as logged in. Navigating to Household Setup screen.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    return Form(
      key: _formKey,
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
          const AppSizedBox(height: 16),
          Text(
            LocaleKeys.authPasswordLabel.tr(),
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
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: context.textSecondary,
              ),
            ),
            validator: ValidateAuthFields.validatePassword,
          ),
          const AppSizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () => context.push(AppRoutes.forgotPassword),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                LocaleKeys.authForgotPassword.tr(),
                style: AppTextStyles.semiBold12.copyWith(
                  color: context.accentPrimary,
                ),
              ),
            ),
          ),
          const AppSizedBox(height: 16),
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              return AppButton(
                text: LocaleKeys.authLoginCta.tr(),
                isLoading: state is AuthLoading,
                onPressed: _onSubmit,
              );
            },
          ),
        ],
      ),
    );
  }
}
