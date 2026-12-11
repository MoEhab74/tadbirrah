import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_buttom.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/core/widgets/app_text_field_widget.dart';

/// Lightweight post-cooking bottom sheet inviting the user to leave a quick
/// note for next time, with 1-tap Egyptian Arabic quick chips + custom input.
class PostCookingQuickNoteSheet extends StatefulWidget {
  const PostCookingQuickNoteSheet({super.key});

  /// Returns the trimmed note text if saved, or `null` if skipped/dismissed.
  static Future<String?> show(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const PostCookingQuickNoteSheet(),
    );
  }

  @override
  State<PostCookingQuickNoteSheet> createState() =>
      _PostCookingQuickNoteSheetState();
}

class _PostCookingQuickNoteSheetState extends State<PostCookingQuickNoteSheet> {
  final _controller = TextEditingController();
  String? _selectedChip;

  List<String> get _quickChips => [
        LocaleKeys.recipeQuickNoteChipLoved.tr(),
        LocaleKeys.recipeQuickNoteChipLessSalt.tr(),
        LocaleKeys.recipeQuickNoteChipMoreOven.tr(),
        LocaleKeys.recipeQuickNoteChipPerfect.tr(),
      ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChipTap(String label) {
    setState(() {
      if (_selectedChip == label) {
        _selectedChip = null;
        if (_controller.text.trim() == label) {
          _controller.clear();
        }
      } else {
        _selectedChip = label;
        _controller.text = label;
        _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: _controller.text.length),
        );
      }
    });
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) return;
    Navigator.of(context).pop(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final canSave = _controller.text.trim().isNotEmpty;

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        20.w,
        14.h,
        20.w,
        bottomInset + 24.h,
      ),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: context.cardBorder,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const AppSizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: context.softSurface,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: context.cardBorder),
                ),
                child: Icon(
                  Icons.edit_note_rounded,
                  color: context.accentPrimary,
                  size: 20.sp,
                ),
              ),
              const AppSizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LocaleKeys.recipeQuickNoteTitle.tr(),
                      style: AppTextStyles.semiBold16.copyWith(
                        color: context.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const AppSizedBox(height: 2),
                    Text(
                      LocaleKeys.recipeQuickNoteSubtitle.tr(),
                      style: AppTextStyles.regular12.copyWith(
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const AppSizedBox(height: 14),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: _quickChips.map((chip) {
              final isSelected = _selectedChip == chip;
              return InkWell(
                onTap: () => _onChipTap(chip),
                borderRadius: BorderRadius.circular(100.r),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: 12.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : context.softSurface,
                    borderRadius: BorderRadius.circular(100.r),
                    border: isSelected
                        ? null
                        : Border.all(color: context.cardBorder),
                  ),
                  child: Text(
                    chip,
                    style: AppTextStyles.semiBold12.copyWith(
                      color: isSelected
                          ? AppColors.onPrimary
                          : context.textPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const AppSizedBox(height: 14),
          AppTextFormField(
            controller: _controller,
            hintText: LocaleKeys.recipeNoteHint.tr(),
            maxLines: 2,
            onChanged: (_) => setState(() {
              if (_selectedChip != null &&
                  _controller.text.trim() != _selectedChip) {
                _selectedChip = null;
              }
            }),
          ),
          const AppSizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: LocaleKeys.recipeQuickNoteSkip.tr(),
                  height: 46.h,
                  fontSize: 13.sp,
                  backgroundColor: context.softSurface,
                  textColor: context.textSecondary,
                  borderColor: context.cardBorder,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const AppSizedBox(width: 10),
              Expanded(
                flex: 2,
                child: AppButton(
                  text: LocaleKeys.recipeSaveBtn.tr(),
                  height: 46.h,
                  fontSize: 13.sp,
                  onPressed: canSave ? _submit : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
