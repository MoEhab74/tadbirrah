import 'package:cached_network_image/cached_network_image.dart';
import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/family/presentation/manager/cubit/family_cubit.dart';

class FamilyVotingWinnerDialog extends StatefulWidget {
  const FamilyVotingWinnerDialog({
    super.key,
    required this.result,
    required this.onOpenRecipe,
    required this.onResetVoting,
  });

  final VotingWinnerResult result;
  final VoidCallback onOpenRecipe;
  final VoidCallback onResetVoting;

  static Future<void> show(
    BuildContext context, {
    required VotingWinnerResult result,
    required VoidCallback onOpenRecipe,
    required VoidCallback onResetVoting,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'voting_winner_dialog',
      barrierColor: Colors.black.withValues(alpha: 0.52),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (dialogContext, _, __) => FamilyVotingWinnerDialog(
        result: result,
        onOpenRecipe: onOpenRecipe,
        onResetVoting: onResetVoting,
      ),
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<FamilyVotingWinnerDialog> createState() =>
      _FamilyVotingWinnerDialogState();
}

class _FamilyVotingWinnerDialogState extends State<FamilyVotingWinnerDialog> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(milliseconds: 2200),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _confettiController.play();
      }
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final winner = widget.result.winner;
    final recipe = winner.recipe;
    final hasImage = recipe.imageUrl != null && recipe.imageUrl!.trim().isNotEmpty;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 24.h),
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsetsDirectional.fromSTEB(20.w, 22.h, 20.w, 16.h),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(28.r),
              border: Border.all(color: context.cardBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Winner Hero Visual
                Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20.r),
                      child: SizedBox(
                        height: 150.h,
                        width: double.infinity,
                        child: hasImage
                            ? CachedNetworkImage(
                                imageUrl: recipe.imageUrl!,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) =>
                                    _buildFallbackBanner(context),
                              )
                            : _buildFallbackBanner(context),
                      ),
                    ),
                    Positioned(
                      bottom: -14.h,
                      child: Container(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: 14.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(100.r),
                          border: Border.all(
                            color: context.cardBg,
                            width: 2.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            HugeIcon(
                              icon: HugeIcons.strokeRoundedChampion,
                              size: 15.sp,
                              color: AppColors.onPrimary,
                            ),
                            const AppSizedBox(width: 6),
                            Text(
                              LocaleKeys.familyWinnerDialogBadge.tr(),
                              style: AppTextStyles.semiBold12.copyWith(
                                color: AppColors.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const AppSizedBox(height: 24),

                // 2. Celebratory Heading & Winner Recipe Name
                Text(
                  LocaleKeys.familyWinnerDialogTitle.tr(),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.semiBold12.copyWith(
                    color: context.accentSecondary,
                  ),
                ),
                const AppSizedBox(height: 4),
                Text(
                  winner.title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.semiBold20.copyWith(
                    color: context.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const AppSizedBox(height: 10),

                // 3. Votes Pill + Recipe Subtitle
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8.w,
                  runSpacing: 6.h,
                  children: [
                    Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: context.oliveBadgeBg,
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Text(
                        LocaleKeys.familyWinnerDialogVotes.tr(
                          namedArgs: {
                            'votes': '${winner.votes}',
                            'total': '${widget.result.totalVotes}',
                          },
                        ),
                        style: AppTextStyles.semiBold12.copyWith(
                          color: context.oliveBadgeText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: context.softSurface,
                        borderRadius: BorderRadius.circular(100.r),
                        border: Border.all(color: context.cardBorder),
                      ),
                      child: Text(
                        winner.subtitle,
                        style: AppTextStyles.regular12.copyWith(
                          color: context.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),

                // 4. Optional Tie-Break Note
                if (widget.result.isTieBreak) ...[
                  const AppSizedBox(height: 12),
                  Container(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      LocaleKeys.familyWinnerDialogTieNote.tr(),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.regular12.copyWith(
                        color: context.accentPrimary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
                const AppSizedBox(height: 20),

                // 5. Primary CTA -> Open Recipe Details
                AppButton(
                  text: LocaleKeys.familyWinnerDialogOpenRecipe.tr(),
                  icon: HugeIcons.strokeRoundedCookingPot,
                  height: 48.h,
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onOpenRecipe();
                  },
                ),
                const AppSizedBox(height: 6),

                // 6. Secondary Actions (New Vote / Close)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onResetVoting();
                      },
                      child: Text(
                        LocaleKeys.familyWinnerDialogNewVote.tr(),
                        style: AppTextStyles.semiBold12.copyWith(
                          color: context.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      '•',
                      style: AppTextStyles.regular12.copyWith(
                        color: context.textSecondary.withValues(alpha: 0.5),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        LocaleKeys.familyCancel.tr(),
                        style: AppTextStyles.semiBold12.copyWith(
                          color: context.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Confetti Burst Overlay at top-center of dialog
          Positioned(
            top: 8.h,
            child: IgnorePointer(
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                numberOfParticles: 28,
                maxBlastForce: 26,
                minBlastForce: 10,
                emissionFrequency: 0.06,
                gravity: 0.25,
                colors: const [
                  AppColors.primary,
                  AppColors.tertiary,
                  AppColors.secondary,
                  Color(0xFFF4B942),
                  Color(0xFFE07A5F),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackBanner(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            AppColors.primary.withValues(alpha: 0.16),
            AppColors.tertiary.withValues(alpha: 0.18),
          ],
        ),
      ),
      child: Center(
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedChampion,
          size: 54.sp,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
