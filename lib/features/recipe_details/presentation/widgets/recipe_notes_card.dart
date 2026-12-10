import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/localization/locale_keys.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';
import 'package:tadbirrah/core/theme/styles/app_text_styles.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/core/widgets/app_sized_box.dart';
import 'package:tadbirrah/features/recipe_details/data/models/cooking_note_model.dart';

class RecipeNotesCard extends StatefulWidget {
  final List<CookingNoteModel> notes;
  final bool isSaving;
  final Future<void> Function(String content) onAddNote;
  final ValueChanged<String> onDeleteNote;

  const RecipeNotesCard({
    super.key,
    required this.notes,
    required this.isSaving,
    required this.onAddNote,
    required this.onDeleteNote,
  });

  @override
  State<RecipeNotesCard> createState() => _RecipeNotesCardState();
}

class _RecipeNotesCardState extends State<RecipeNotesCard> {
  final _controller = TextEditingController();
  bool _showInput = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.isSaving) return;

    await widget.onAddNote(text);
    if (!mounted) return;
    _controller.clear();
    setState(() => _showInput = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.all(16.w),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: context.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                LocaleKeys.recipeNotesTitle.tr(),
                style: AppTextStyles.semiBold16.copyWith(
                  color: context.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _showInput = !_showInput),
                style: TextButton.styleFrom(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: 8.w,
                    vertical: 4.h,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  LocaleKeys.recipeAddNoteBtn.tr(),
                  style: AppTextStyles.semiBold12.copyWith(
                    color: context.accentPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          if (_showInput) ...[
            const AppSizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    style: AppTextStyles.regular14.copyWith(
                      color: context.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: LocaleKeys.recipeNoteHint.tr(),
                      hintStyle: AppTextStyles.regular12.copyWith(
                        color: context.textSecondary,
                      ),
                      filled: true,
                      fillColor: context.softSurface,
                      isDense: true,
                      contentPadding: EdgeInsetsDirectional.symmetric(
                        horizontal: 12.w,
                        vertical: 11.h,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: context.cardBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: context.cardBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: context.accentPrimary),
                      ),
                    ),
                  ),
                ),
                const AppSizedBox(width: 8),
                ElevatedButton(
                  onPressed: widget.isSaving ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    elevation: 0,
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: 14.w,
                      vertical: 11.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: widget.isSaving
                      ? SizedBox(
                          width: 16.w,
                          height: 16.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : Text(
                          LocaleKeys.recipeSaveBtn.tr(),
                          style: AppTextStyles.semiBold12.copyWith(
                            color: AppColors.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ],
            ),
          ],

          const AppSizedBox(height: 10),
          if (widget.notes.isEmpty)
            Text(
              LocaleKeys.recipeNotesEmpty.tr(),
              style: AppTextStyles.regular12.copyWith(
                color: context.textSecondary,
                height: 1.5,
              ),
            )
          else
            Column(
              children: widget.notes.map((note) {
                return Container(
                  margin: EdgeInsetsDirectional.only(bottom: 8.h),
                  padding: EdgeInsetsDirectional.fromSTEB(
                    12.w,
                    10.h,
                    8.w,
                    10.h,
                  ),
                  decoration: BoxDecoration(
                    color: context.softSurface,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: context.cardBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          '"${note.content}"',
                          style: AppTextStyles.regular14.copyWith(
                            fontSize: 13.sp,
                            color: context.textPrimary,
                            height: 1.5,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => widget.onDeleteNote(note.id),
                        borderRadius: BorderRadius.circular(8.r),
                        child: Padding(
                          padding: EdgeInsets.all(4.w),
                          child: Icon(
                            Icons.close_rounded,
                            size: 16.sp,
                            color: context.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
