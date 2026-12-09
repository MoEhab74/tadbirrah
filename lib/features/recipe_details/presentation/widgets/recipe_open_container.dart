import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadbirrah/core/services/get_it_service.dart';
import 'package:tadbirrah/core/theme/styles/theme_extensions.dart';
import 'package:tadbirrah/features/home/data/models/recipe_model.dart';
import 'package:tadbirrah/features/recipe_details/presentation/manager/cubit/recipe_details_cubit.dart';
import 'package:tadbirrah/features/recipe_details/presentation/views/recipe_details_view.dart';

/// Smoothly expands a recipe card from its exact spot on screen into [RecipeDetailsView].
class RecipeOpenContainer extends StatelessWidget {
  final RecipeModel recipe;
  final Widget Function(VoidCallback openContainer) closedBuilder;

  const RecipeOpenContainer({
    super.key,
    required this.recipe,
    required this.closedBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return OpenContainer(
      useRootNavigator: true,
      transitionType: ContainerTransitionType.fadeThrough,
      transitionDuration: const Duration(milliseconds: 420),
      closedElevation: 0,
      openElevation: 0,
      closedColor: Colors.transparent,
      openColor: context.scaffoldBg,
      middleColor: context.scaffoldBg,
      closedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22.r),
      ),
      tappable: false,
      closedBuilder: (context, openContainer) => Material(
        type: MaterialType.transparency,
        child: closedBuilder(openContainer),
      ),
      openBuilder: (context, _) => BlocProvider(
        create: (_) => getIt<RecipeDetailsCubit>()..loadRecipe(recipe),
        child: const RecipeDetailsView(),
      ),
    );
  }
}
