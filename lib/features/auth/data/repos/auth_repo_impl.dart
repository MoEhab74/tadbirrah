import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tadbirrah/core/api/api_endpoints.dart';
import 'package:tadbirrah/core/database/app_database.dart';
import 'package:tadbirrah/core/errors/errors/error_model.dart';
import 'package:tadbirrah/core/services/household_setup_service.dart';
import 'package:tadbirrah/features/auth/data/models/auth_user_model.dart';
import 'package:tadbirrah/features/auth/data/repos/auth_repo.dart';
import 'package:tadbirrah/features/shopping_list/data/repos/shopping_repo.dart';

class AuthRepoImpl implements AuthRepo {
  final SupabaseClient supabaseClient;
  final HouseholdSetupService householdSetupService;
  final AppDatabase appDatabase;
  final ShoppingRepo shoppingRepo;

  AuthRepoImpl({
    required this.supabaseClient,
    required this.householdSetupService,
    required this.appDatabase,
    required this.shoppingRepo,
  });

  @override
  Future<Either<ErrorModel, AuthUserModel>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await supabaseClient.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final user = response.user;
      if (user == null) {
        return const Left(
          ErrorModel(errorMessage: 'تعذر تسجيل الدخول، حاول مرة أخرى.'),
        );
      }
      final isSetupCompleted = await _syncHouseholdSetupStatus(user.id);
      return Right(
        AuthUserModel.fromSupabaseUser(
          user,
          isHouseholdSetupCompleted: isSetupCompleted,
        ),
      );
    } on AuthException catch (e) {
      return Left(
        ErrorModel(
          statusCode: int.tryParse(e.statusCode ?? ''),
          errorMessage: _mapAuthErrorMessage(e.message),
        ),
      );
    } catch (e) {
      return const Left(
        ErrorModel(
            errorMessage: 'حدث خطأ غير متوقع، تأكد من الاتصال بالإنترنت.'),
      );
    }
  }

  @override
  Future<Either<ErrorModel, AuthUserModel>> signUp({
    required String familyName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await supabaseClient.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'family_name': familyName.trim()},
      );

      final user = response.user;
      if (user == null) {
        return const Left(
          ErrorModel(errorMessage: 'تعذر إنشاء الحساب، حاول مرة أخرى.'),
        );
      }
      await householdSetupService.clearHouseholdSetupScreenSeen();
      return Right(
        AuthUserModel.fromSupabaseUser(
          user,
          isHouseholdSetupCompleted: false,
        ),
      );
    } on AuthException catch (e) {
      return Left(
        ErrorModel(
          statusCode: int.tryParse(e.statusCode ?? ''),
          errorMessage: _mapAuthErrorMessage(e.message),
        ),
      );
    } catch (e) {
      return const Left(
        ErrorModel(
            errorMessage: 'حدث خطأ غير متوقع، تأكد من الاتصال بالإنترنت.'),
      );
    }
  }

  @override
  Future<Either<ErrorModel, AuthUserModel>> signInWithGoogle() async {
    try {
      final webClientId = ApiKeys.googleWebClientId;
      if (webClientId == null || webClientId.isEmpty) {
        return const Left(
          ErrorModel(
              errorMessage: 'إعدادات تسجيل الدخول عبر Google غير مكتملة.'),
        );
      }

      final googleSignIn = GoogleSignIn(serverClientId: webClientId);
      final googleUser = await googleSignIn.signIn();

      // User closed the Google picker without choosing an account
      if (googleUser == null) {
        return const Left(
          ErrorModel(errorMessage: 'تم إلغاء تسجيل الدخول عبر Google.'),
        );
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;

      if (idToken == null) {
        return const Left(
          ErrorModel(errorMessage: 'تعذر الحصول على رمز التحقق من Google.'),
        );
      }

      final response = await supabaseClient.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      final user = response.user;
      if (user == null) {
        return const Left(
          ErrorModel(errorMessage: 'تعذر تسجيل الدخول، حاول مرة أخرى.'),
        );
      }

      final isSetupCompleted = await _syncHouseholdSetupStatus(user.id);
      return Right(
        AuthUserModel.fromSupabaseUser(
          user,
          isHouseholdSetupCompleted: isSetupCompleted,
        ),
      );
    } on AuthException catch (e) {
      return Left(
        ErrorModel(
          statusCode: int.tryParse(e.statusCode ?? ''),
          errorMessage: _mapAuthErrorMessage(e.message),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('Google Sign-In error: $e\n$stackTrace');
      return const Left(
        ErrorModel(errorMessage: 'حدث خطأ أثناء تسجيل الدخول عبر Google.'),
      );
    }
  }

  @override
  Future<Either<ErrorModel, void>> logout() async {
    try {
      await supabaseClient.auth.signOut();

      // Best-effort Google Sign-In signOut so the account picker shows next time.
      try {
        final webClientId = ApiKeys.googleWebClientId;
        final googleSignIn = webClientId != null && webClientId.isNotEmpty
            ? GoogleSignIn(serverClientId: webClientId)
            : GoogleSignIn();
        await googleSignIn.signOut();
      } catch (_) {}

      await appDatabase.clearUserCache();
      await householdSetupService.clearHouseholdSetupScreenSeen();
      await shoppingRepo.clearAll();

      return const Right(null);
    } on AuthException catch (e) {
      return Left(
        ErrorModel(
          statusCode: int.tryParse(e.statusCode ?? ''),
          errorMessage: _mapAuthErrorMessage(e.message),
        ),
      );
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر تسجيل الخروج، حاول مرة أخرى.'),
      );
    }
  }

  @override
  Future<Either<ErrorModel, void>> deleteAccount() async {
    try {
      await supabaseClient.rpc('delete_own_account');

      try {
        await supabaseClient.auth.signOut();
      } catch (_) {}

      try {
        final webClientId = ApiKeys.googleWebClientId;
        final googleSignIn = webClientId != null && webClientId.isNotEmpty
            ? GoogleSignIn(serverClientId: webClientId)
            : GoogleSignIn();
        await googleSignIn.signOut();
      } catch (_) {}

      await appDatabase.clearUserCache();
      await householdSetupService.clearHouseholdSetupScreenSeen();
      await shoppingRepo.clearAll();

      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(
        ErrorModel(
          errorMessage: e.message.isNotEmpty
              ? e.message
              : 'تعذر حذف الحساب، تأكد من تفعيل دالة حذف الحساب على الخادم.',
        ),
      );
    } on AuthException catch (e) {
      return Left(
        ErrorModel(
          statusCode: int.tryParse(e.statusCode ?? ''),
          errorMessage: _mapAuthErrorMessage(e.message),
        ),
      );
    } catch (_) {
      return const Left(
        ErrorModel(errorMessage: 'تعذر حذف الحساب، حاول مرة أخرى.'),
      );
    }
  }

  @override
  Future<Either<ErrorModel, void>> sendPasswordResetOtp({
    required String email,
  }) async {
    try {
      await supabaseClient.auth.resetPasswordForEmail(email.trim());
      return const Right(null);
    } on AuthException catch (e) {
      return Left(
        ErrorModel(
          statusCode: int.tryParse(e.statusCode ?? ''),
          errorMessage: _mapAuthErrorMessage(e.message),
        ),
      );
    } catch (_) {
      return const Left(
        ErrorModel(
          errorMessage: 'تعذر إرسال كود التحقق، تأكد من الاتصال بالإنترنت.',
        ),
      );
    }
  }

  @override
  Future<Either<ErrorModel, void>> verifyPasswordResetOtp({
    required String email,
    required String token,
  }) async {
    try {
      await supabaseClient.auth.verifyOTP(
        email: email.trim(),
        token: token.trim(),
        type: OtpType.recovery,
      );
      return const Right(null);
    } on AuthException catch (e) {
      return Left(
        ErrorModel(
          statusCode: int.tryParse(e.statusCode ?? ''),
          errorMessage: _mapAuthErrorMessage(e.message),
        ),
      );
    } catch (_) {
      return const Left(
        ErrorModel(
          errorMessage: 'تعذر التحقق من الكود، حاول مرة أخرى.',
        ),
      );
    }
  }

  @override
  Future<Either<ErrorModel, void>> updatePassword({
    required String newPassword,
  }) async {
    try {
      await supabaseClient.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      // Sign out the temporary recovery session so the user signs in cleanly.
      try {
        await supabaseClient.auth.signOut();
      } catch (_) {}
      return const Right(null);
    } on AuthException catch (e) {
      return Left(
        ErrorModel(
          statusCode: int.tryParse(e.statusCode ?? ''),
          errorMessage: _mapAuthErrorMessage(e.message),
        ),
      );
    } catch (_) {
      return const Left(
        ErrorModel(
          errorMessage: 'تعذر تحديث كلمة المرور، حاول مرة أخرى.',
        ),
      );
    }
  }

  Future<bool> _syncHouseholdSetupStatus(String userId) async {
    try {
      final data = await supabaseClient
          .from('households')
          .select('onboarding_completed')
          .eq('id', userId)
          .maybeSingle();

      final isCompleted = (data?['onboarding_completed'] as bool?) ?? false;
      if (isCompleted) {
        await householdSetupService.setHouseholdSetupScreenSeen();
      } else {
        await householdSetupService.clearHouseholdSetupScreenSeen();
      }
      return isCompleted;
    } catch (_) {
      return await householdSetupService.isHouseholdSetupScreenSeen();
    }
  }

  String _mapAuthErrorMessage(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
    }
    if (lower.contains('email not confirmed')) {
      return 'يرجى تأكيد بريدك الإلكتروني أولاً قبل تسجيل الدخول.';
    }
    if (lower.contains('user already registered') ||
        lower.contains('already been registered')) {
      return 'هذا البريد الإلكتروني مسجل بالفعل.';
    }
    if (lower.contains('password should be at least')) {
      return 'كلمة المرور ضعيفة، يجب أن تكون 6 أحرف على الأقل.';
    }
    if (lower.contains('rate limit') || lower.contains('for security purposes')) {
      return 'حاولت كثيراً، انتظر لحظة ثم حاول مرة أخرى.';
    }
    if (lower.contains('token has expired') ||
        lower.contains('otp_expired') ||
        lower.contains('invalid') && lower.contains('token')) {
      return 'كود التحقق غير صحيح أو منتهي الصلاحية.';
    }
    if (lower.contains('different from the old password') ||
        lower.contains('same_password')) {
      return 'كلمة المرور الجديدة يجب أن تختلف عن القديمة.';
    }
    if (lower.contains('error sending recovery email') ||
        lower.contains('unexpected_failure')) {
      return 'تعذر إرسال بريد التحقق حالياً، حاول مرة أخرى بعد قليل.';
    }
    return message;
  }
}
