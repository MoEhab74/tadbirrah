import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/family/presentation/widgets/family_voting_candidate_card.dart';
import 'package:tadbirrah/features/family/presentation/widgets/family_voting_status_card.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';

class FamilyVotingCandidateUi {
  const FamilyVotingCandidateUi({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.votes,
    required this.recipe,
  });

  final String id;
  final String title;
  final String subtitle;
  final int votes;
  final RecipeModel recipe;

  FamilyVotingCandidateUi copyWith({int? votes}) {
    return FamilyVotingCandidateUi(
      id: id,
      title: title,
      subtitle: subtitle,
      votes: votes ?? this.votes,
      recipe: recipe,
    );
  }
}

class FamilyVotingSection extends StatelessWidget {
  const FamilyVotingSection({
    super.key,
    required this.candidates,
    required this.totalVoters,
    required this.onVoteTap,
    required this.onConfirmWinnerTap,
    required this.onResetTap,
    this.canShuffle = false,
    this.onShuffleTap,
  });

  final List<FamilyVotingCandidateUi> candidates;
  final int totalVoters;
  final ValueChanged<String> onVoteTap;
  final VoidCallback onConfirmWinnerTap;
  final VoidCallback onResetTap;
  final bool canShuffle;
  final VoidCallback? onShuffleTap;

  @override
  Widget build(BuildContext context) {
    final _ = context.locale;
    final totalVotes = candidates.fold<int>(0, (sum, c) => sum + c.votes);
    final maxVotes = candidates.isEmpty
        ? 0
        : candidates.map((c) => c.votes).reduce((a, b) => a > b ? a : b);
    final leader = maxVotes > 0
        ? candidates.firstWhere((c) => c.votes == maxVotes)
        : null;
    final isVotingDone = totalVoters > 0 && totalVotes >= totalVoters;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FamilyVotingStatusCard(
          votedCount: totalVotes,
          totalVoters: totalVoters,
          leaderName: leader?.title,
        ),
        const AppSizedBox(height: 14),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: candidates.length,
          separatorBuilder: (_, __) => const AppSizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = candidates[index];
            final share = totalVotes > 0
                ? ((item.votes / totalVotes) * 100).round()
                : 0;
            final isLeader = maxVotes > 0 && item.votes == maxVotes;

            return FamilyVotingCandidateCard(
              title: item.title,
              subtitle: item.subtitle,
              votes: item.votes,
              sharePercent: share,
              isLeader: isLeader,
              isVotingDone: isVotingDone,
              onVoteTap: () => onVoteTap(item.id),
            );
          },
        ),
        const AppSizedBox(height: 18),
        AppButton(
          text: LocaleKeys.familyConfirmWinner.tr(),
          height: 50,
          onPressed: onConfirmWinnerTap,
        ),
        const AppSizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (canShuffle && onShuffleTap != null) ...[
              TextButton.icon(
                onPressed: onShuffleTap,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                ),
                icon: Icon(Icons.shuffle_rounded, size: 16.sp),
                label: Text(
                  LocaleKeys.familyShuffleCandidates.tr(),
                  style: AppTextStyles.semiBold12.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
              Text(
                '•',
                style: AppTextStyles.regular12.copyWith(
                  color: AppColors.outline.withValues(alpha: 0.5),
                ),
              ),
            ],
            TextButton(
              onPressed: onResetTap,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.outline,
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
              ),
              child: Text(
                LocaleKeys.familyResetVoting.tr(),
                style: AppTextStyles.semiBold12.copyWith(
                  color: AppColors.outline,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
