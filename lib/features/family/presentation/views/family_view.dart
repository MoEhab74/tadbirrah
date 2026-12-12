import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:tadbirrah/core/functions/animated_snack_bar.dart';
import 'package:tadbirrah/core/functions/app_warning_dialog.dart';
import 'package:tadbirrah/core/functions/screen_transition_overlay.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/routing/app_routes.dart';
import 'package:tadbirrah/core/shared/household/cubit/household_cubit.dart';
import 'package:tadbirrah/core/shared/household/data/models/household_model.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/theme_cubit.dart';
import 'package:tadbirrah/core/widgets/app_offline_widget.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/family/presentation/manager/cubit/family_cubit.dart';
import 'package:tadbirrah/features/family/presentation/widgets/edit_disliked_ingredients_bottom_sheet.dart';
import 'package:tadbirrah/features/family/presentation/widgets/family_header_section.dart';
import 'package:tadbirrah/features/family/presentation/widgets/family_loading_skilltone.dart';
import 'package:tadbirrah/features/family/presentation/widgets/family_profile_section.dart';
import 'package:tadbirrah/features/family/presentation/widgets/family_voting_empty_state.dart';
import 'package:tadbirrah/features/family/presentation/widgets/family_voting_section.dart';
import 'package:tadbirrah/features/family/presentation/widgets/family_voting_winner_dialog.dart';

class FamilyView extends StatefulWidget {
  const FamilyView({
    super.key,
    this.openVotingTab = false,
    this.votingRequestId,
  });

  final bool openVotingTab;
  final String? votingRequestId;

  static const List<String> _allCategories = [
    'اقتصادي',
    'فراخ',
    'طواجن',
    'سريع',
    'لحوم',
    'شعبي',
  ];

  @override
  State<FamilyView> createState() => _FamilyViewState();
}

class _FamilyViewState extends State<FamilyView> {
  @override
  void initState() {
    super.initState();
    if (widget.openVotingTab) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<FamilyCubit>().selectTab(true);
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant FamilyView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.openVotingTab &&
        (widget.votingRequestId != oldWidget.votingRequestId ||
            !oldWidget.openVotingTab)) {
      context.read<FamilyCubit>().selectTab(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final familyCubit = context.read<FamilyCubit>();
    final householdCubit = context.read<HouseholdCubit>();

    return BlocListener<FamilyCubit, FamilyState>(
      listenWhen: (prev, curr) =>
          curr.isLoggedOut != prev.isLoggedOut ||
          (curr.winnerResult != null &&
              curr.winnerResult != prev.winnerResult) ||
          (curr.feedbackMessage != null &&
              curr.feedbackMessage != prev.feedbackMessage) ||
          (curr.errorMessage != null && curr.errorMessage != prev.errorMessage),
      listener: (context, state) {
        if (state.isLoggedOut) {
          context.go(AppRoutes.auth);
          return;
        }
        if (state.winnerResult != null) {
          final result = state.winnerResult!;
          familyCubit.clearWinnerResult();
          FamilyVotingWinnerDialog.show(
            context,
            result: result,
            onOpenRecipe: () => context.push(
              AppRoutes.recipeDetails,
              extra: result.winner.recipe,
            ),
            onResetVoting: familyCubit.resetVotes,
          );
          return;
        }
        if (state.feedbackMessage != null) {
          AppSnackBar.showSuccess(context, message: state.feedbackMessage!);
        } else if (state.errorMessage != null) {
          AppSnackBar.showError(context, message: state.errorMessage!);
        }
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: () async {
              await Future.wait([
                householdCubit.loadHousehold(),
                familyCubit.loadFamilyData(),
              ]);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsetsDirectional.fromSTEB(16.w, 14.h, 16.w, 120.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BlocBuilder<HouseholdCubit, HouseholdState>(
                    buildWhen: (prev, curr) =>
                        prev.household?.name != curr.household?.name ||
                        prev.household?.familySize !=
                            curr.household?.familySize,
                    builder: (context, householdState) {
                      final household = householdState.household ??
                          const HouseholdModel(id: '');
                      return BlocBuilder<FamilyCubit, FamilyState>(
                        buildWhen: (prev, curr) =>
                            prev.isVotingTab != curr.isVotingTab ||
                            prev.totalVotes != curr.totalVotes,
                        builder: (context, familyState) {
                          return FamilyHeaderSection(
                            familyName: household.name,
                            isVotingTab: familyState.isVotingTab,
                            votedCount: familyState.totalVotes,
                            totalVoters: household.familySize,
                            onTabChanged: familyCubit.selectTab,
                          );
                        },
                      );
                    },
                  ),
                  const AppSizedBox(height: 16),
                  BlocBuilder<FamilyCubit, FamilyState>(
                    buildWhen: (prev, curr) =>
                        prev.status != curr.status ||
                        prev.isVotingTab != curr.isVotingTab ||
                        prev.candidates != curr.candidates ||
                        prev.canShuffleCandidates !=
                            curr.canShuffleCandidates ||
                        prev.allIngredients != curr.allIngredients ||
                        prev.isArabic != curr.isArabic ||
                        prev.isLightTheme != curr.isLightTheme,
                    builder: (context, familyState) {
                      if (familyState.isVotingTab &&
                          familyState.status == FamilyStatus.loading &&
                          familyState.candidates.isEmpty) {
                        return const FamilyLoadingSkeleton();
                      }

                      if (familyState.status == FamilyStatus.failure &&
                          familyState.candidates.isEmpty &&
                          familyState.isVotingTab) {
                        return AppOfflineWidget(
                          subtitle: LocaleKeys.familyOfflineSubtitle.tr(),
                          onRetry: familyCubit.loadFamilyData,
                          secondaryActionLabel:
                              LocaleKeys.familyOpenKitchenOffline.tr(),
                          onSecondaryAction: () =>
                              context.go(AppRoutes.kitchen),
                        );
                      }

                      return BlocBuilder<HouseholdCubit, HouseholdState>(
                        builder: (context, householdState) {
                          final household = householdState.household ??
                              const HouseholdModel(id: '');

                          return AnimatedSwitcher(
                            duration: const Duration(milliseconds: 260),
                            switchInCurve: Curves.easeOut,
                            switchOutCurve: Curves.easeIn,
                            transitionBuilder: (child, animation) =>
                                FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                            child: familyState.isVotingTab
                                ? (familyState.candidates.isEmpty
                                    ? FamilyVotingEmptyState(
                                        key: const ValueKey(
                                            'family_voting_empty'),
                                        onRefreshTap:
                                            familyCubit.loadFamilyData,
                                      )
                                    : FamilyVotingSection(
                                        key:
                                            const ValueKey('family_voting_tab'),
                                        candidates: familyState.candidates,
                                        totalVoters: household.familySize,
                                        onVoteTap: (id) => familyCubit.castVote(
                                          id,
                                          familySize: household.familySize,
                                        ),
                                        onConfirmWinnerTap:
                                            familyCubit.confirmWinner,
                                        onResetTap: familyCubit.resetVotes,
                                        canShuffle:
                                            familyState.canShuffleCandidates,
                                        onShuffleTap:
                                            familyCubit.shuffleCandidates,
                                      ))
                                : FamilyProfileSection(
                                    key: const ValueKey('family_profile_tab'),
                                    householdName: household.name,
                                    familySize: household.familySize,
                                    dailyBudget: household.dailyBudget.round(),
                                    allCategories: FamilyView._allCategories,
                                    selectedCategories:
                                        household.preferredCategories.toSet(),
                                    dislikedSummary:
                                        familyState.dislikedSummaryFor(
                                      household.dislikedIngredientIds,
                                    ),
                                    notificationsEnabled:
                                        household.notificationsEnabled,
                                    reminderTime: household.reminderTime,
                                    isArabic:
                                        context.locale.languageCode == 'ar',
                                    isLightTheme:
                                        context.watch<ThemeCubit>().state !=
                                            ThemeMode.dark,
                                    onHouseholdNameChanged: (value) =>
                                        familyCubit.updateHouseholdName(
                                      value,
                                      householdCubit,
                                    ),
                                    onFamilySizeChanged: (value) =>
                                        familyCubit.updateFamilySize(
                                      value,
                                      householdCubit,
                                    ),
                                    onBudgetChanged: (value) =>
                                        familyCubit.updateDailyBudget(
                                      value,
                                      householdCubit,
                                    ),
                                    onToggleCategory: (category) =>
                                        familyCubit.togglePreferredCategory(
                                      category,
                                      householdCubit,
                                    ),
                                    onEditDislikedTap: () =>
                                        EditDislikedIngredientsBottomSheet.show(
                                      context,
                                      allIngredients:
                                          familyState.allIngredients,
                                      initialSelectedIds:
                                          household.dislikedIngredientIds,
                                      onSave: (ids) =>
                                          familyCubit.updateDislikedIngredients(
                                        ids,
                                        householdCubit,
                                      ),
                                    ),
                                    onNotificationsChanged: (enabled) =>
                                        familyCubit.toggleNotifications(
                                      enabled,
                                      householdCubit,
                                    ),
                                    onReminderTimeTap: () async {
                                      final parts =
                                          household.reminderTime.split(':');
                                      final initial = TimeOfDay(
                                        hour: (parts.isNotEmpty
                                                ? int.tryParse(parts[0])
                                                : null) ??
                                            11,
                                        minute: (parts.length > 1
                                                ? int.tryParse(parts[1])
                                                : null) ??
                                            0,
                                      );
                                      final picked = await showTimePicker(
                                        context: context,
                                        initialTime: initial,
                                      );
                                      if (picked != null && context.mounted) {
                                        familyCubit.updateReminderTime(
                                          picked,
                                          householdCubit,
                                        );
                                      }
                                    },
                                    onLanguageChanged: (isArabic) {
                                      final currentIsArabic =
                                          context.locale.languageCode == 'ar';
                                      if (isArabic == currentIsArabic) return;
                                      final isDark =
                                          context.read<ThemeCubit>().state ==
                                              ThemeMode.dark;
                                      runScreenSweepTransition(
                                        context,
                                        sweepColor: isDark
                                            ? AppColors.backgroundDark
                                            : AppColors.surface,
                                        icon: Icons.translate_rounded,
                                        iconColor: isDark
                                            ? AppColors.inversePrimary
                                            : AppColors.primary,
                                        onApplyChange: () => context.setLocale(
                                          Locale(isArabic ? 'ar' : 'en'),
                                        ),
                                      );
                                    },
                                    onThemeChanged: (isLight) {
                                      final currentIsLight =
                                          context.read<ThemeCubit>().state !=
                                              ThemeMode.dark;
                                      if (isLight == currentIsLight) return;
                                      runScreenSweepTransition(
                                        context,
                                        sweepColor: isLight
                                            ? AppColors.surface
                                            : AppColors.backgroundDark,
                                        icon: isLight
                                            ? Icons.wb_sunny_rounded
                                            : Icons.nightlight_round,
                                        iconColor: isLight
                                            ? AppColors.primary
                                            : AppColors.inversePrimary,
                                        onApplyChange: () => context
                                            .read<ThemeCubit>()
                                            .setTheme(isLight),
                                      );
                                    },
                                    onLogoutTap: () => showAppWarningDialog(
                                      context,
                                      title: LocaleKeys.familyLogout.tr(),
                                      message: LocaleKeys
                                          .familyLogoutConfirmMessage
                                          .tr(),
                                      confirmText: LocaleKeys.familyLogout.tr(),
                                      cancelText: LocaleKeys.familyCancel.tr(),
                                      isDestructive: true,
                                      onConfirm: familyCubit.logout,
                                    ),
                                    onDeleteAccountTap: () =>
                                        showAppWarningDialog(
                                      context,
                                      title: LocaleKeys
                                          .familyDeleteAccountConfirmTitle
                                          .tr(),
                                      message: LocaleKeys
                                          .familyDeleteAccountConfirmMessage
                                          .tr(),
                                      confirmText: LocaleKeys
                                          .familyDeleteAccountConfirmCta
                                          .tr(),
                                      cancelText: LocaleKeys.familyCancel.tr(),
                                      isDestructive: true,
                                      onConfirm: familyCubit.deleteAccount,
                                    ),
                                  ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
