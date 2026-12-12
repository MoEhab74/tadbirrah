import 'package:easy_localization/easy_localization.dart';

abstract class LocaleKeys {
  // Navigation keys
  static const navHome = 'nav.home';
  static const navKitchen = 'nav.kitchen';
  static const navFavorites = 'nav.favorites';
  static const navFamily = 'nav.family';

  // Top bar
  static const topBarWelcome = 'top_bar.welcome';

  // Categories
  static const categoryBudget = 'categories.budget';
  static const categoryChicken = 'categories.chicken';
  static const categoryCasseroles = 'categories.casseroles';
  static const categoryQuick = 'categories.quick';
  static const categoryMeat = 'categories.meat';
  static const categoryTraditional = 'categories.traditional';

  // Family feature keys
  static const familyTitle = 'family.title';
  static const familyProfileSubtitle = 'family.profile_subtitle';
  static const familyVotingSubtitle = 'family.voting_subtitle';
  static const familyTabProfile = 'family.tab_profile';
  static const familyTabVoting = 'family.tab_voting';
  static const familyVotedProgress = 'family.voted_progress';
  static const familyBasicsTitle = 'family.basics_title';
  static const familyQuickEdit = 'family.quick_edit';
  static const familyHouseholdName = 'family.household_name';
  static const familyEditNameTitle = 'family.edit_name_title';
  static const familyEditNameHint = 'family.edit_name_hint';
  static const familyEditNameEmptyError = 'family.edit_name_empty_error';
  static const familyEditNameSuccess = 'family.edit_name_success';
  static const familySize = 'family.family_size';
  static const familySizeHint = 'family.family_size_hint';
  static const familyMembersCount = 'family.members_count';
  static const familyDailyBudget = 'family.daily_budget';
  static const familyEgpAmount = 'family.egp_amount';
  static const familyFoodPrefsTitle = 'family.food_prefs_title';
  static const familyFoodPrefsHint = 'family.food_prefs_hint';
  static const familyDislikedTitle = 'family.disliked_title';
  static const familyDislikedEmpty = 'family.disliked_empty';
  static const familyDislikedCount = 'family.disliked_count';
  static const familyEdit = 'family.edit';
  static const familyDailyReminder = 'family.daily_reminder';
  static const familyDailyReminderTime = 'family.daily_reminder_time';
  static const familyLanguage = 'family.language';
  static const familyTheme = 'family.theme';
  static const familyThemeLight = 'family.theme_light';
  static const familyThemeDark = 'family.theme_dark';
  static const familyLogout = 'family.logout';
  static const familyLogoutConfirmMessage = 'family.logout_confirm_message';
  static const familyDeleteAccount = 'family.delete_account';
  static const familyDeleteAccountConfirmTitle =
      'family.delete_account_confirm_title';
  static const familyDeleteAccountConfirmMessage =
      'family.delete_account_confirm_message';
  static const familyDeleteAccountConfirmCta =
      'family.delete_account_confirm_cta';
  static const familyCancel = 'family.cancel';
  static const familyVotingComplete = 'family.voting_complete';
  static const familyVotingTurn = 'family.voting_turn';
  static const familyVotingWinnerPrefix = 'family.voting_winner_prefix';
  static const familyVotingPassPhone = 'family.voting_pass_phone';
  static const familyVotedLabel = 'family.voted_label';
  static const familyLeaderBadge = 'family.leader_badge';
  static const familyVoteButton = 'family.vote_button';
  static const familyVotesCount = 'family.votes_count';
  static const familyConfirmWinner = 'family.confirm_winner';
  static const familyResetVoting = 'family.reset_voting';
  static const familyShuffleCandidates = 'family.shuffle_candidates';
  static const familyEmptyVotingTitle = 'family.empty_voting_title';
  static const familyEmptyVotingSubtitle = 'family.empty_voting_subtitle';
  static const familyRefreshSuggestions = 'family.refresh_suggestions';
  static const familyOfflineSubtitle = 'family.offline_subtitle';
  static const familyOpenKitchenOffline = 'family.open_kitchen_offline';
  static const familySelectedCount = 'family.selected_count';
  static const familySearchIngredientHint = 'family.search_ingredient_hint';
  static const familyNoMatchingIngredients = 'family.no_matching_ingredients';
  static const familySaveChanges = 'family.save_changes';
  static const familyWinnerDialogBadge = 'family.winner_dialog_badge';
  static const familyWinnerDialogTitle = 'family.winner_dialog_title';
  static const familyWinnerDialogVotes = 'family.winner_dialog_votes';
  static const familyWinnerDialogTieNote = 'family.winner_dialog_tie_note';
  static const familyWinnerDialogOpenRecipe =
      'family.winner_dialog_open_recipe';
  static const familyWinnerDialogNewVote = 'family.winner_dialog_new_vote';
  static const familyVotingNoExtraCost = 'family.voting_no_extra_cost';
  static const familyVotingAllAvailable = 'family.voting_all_available';
  static const familyVotingAvailableRatio = 'family.voting_available_ratio';
  static const familyVotingPickOneFirst = 'family.voting_pick_one_first';
  static const familyLoadError = 'family.load_error';
  static const familySaveError = 'family.save_error';

  // Home feature keys
  static const homeOfflineSubtitle = 'home.offline_subtitle';
  static const homeTodaySuggestions = 'home.today_suggestions';
  static const homeSuitableRecipesCount = 'home.suitable_recipes_count';
  static const homeNoSuggestions = 'home.no_suggestions';
  static const homeDailyLunchBudget = 'home.daily_lunch_budget';
  static const homeEgpCurrency = 'home.egp_currency';
  static const homeEnoughForMembers = 'home.enough_for_members';
  static const homeEditBudget = 'home.edit_budget';
  static const homeEditBudgetTitle = 'home.edit_budget_title';
  static const homeEditBudgetSubtitle = 'home.edit_budget_subtitle';
  static const homeKitchenPreviewTitle = 'home.kitchen_preview_title';
  static const homeAvailableItemsCount = 'home.available_items_count';
  static const homeKitchenEmptyHint = 'home.kitchen_empty_hint';
  static const homeOpenKitchenCta = 'home.open_kitchen_cta';
  static const homeAllRecipes = 'home.all_recipes';
  static const homeEgyptianRecipesCount = 'home.egyptian_recipes_count';
  static const homeFamilyVoting = 'home.family_voting';
  static const homeFamilyVotingSubtitle = 'home.family_voting_subtitle';
  static const homeMatchFromKitchen = 'home.match_from_kitchen';
  static const homeMinutesShort = 'home.minutes_short';
  static const homeAvailableIngredientsRatio = 'home.available_ingredients_ratio';
  static const homeReadyFromPantry = 'home.ready_from_pantry';
  static const homeMissingCostApprox = 'home.missing_cost_approx';
  static const homeViewRecipeCta = 'home.view_recipe_cta';
  static const homeDontLikeSuggestions = 'home.dont_like_suggestions';
  static const homeGetAlternatives = 'home.get_alternatives';
  static const homeShuffleCta = 'home.shuffle_cta';
  static const homeRescueBadge = 'home.rescue_badge';

  // Common keys
  static const commonAll = 'common.all';
  static const commonOfflineTitle = 'common.offline_title';
  static const commonOfflineDefaultSubtitle = 'common.offline_default_subtitle';
  static const commonRetry = 'common.retry';

  // Favorites feature keys
  static const favoritesTitle = 'favorites.title';
  static const favoritesSubtitle = 'favorites.subtitle';
  static const favoritesSavedOne = 'favorites.saved_one';
  static const favoritesSavedTwo = 'favorites.saved_two';
  static const favoritesSavedCount = 'favorites.saved_count';
  static const favoritesOfflineSubtitle = 'favorites.offline_subtitle';
  static const favoritesRemovedMessage = 'favorites.removed_message';
  static const favoritesReadinessTitle = 'favorites.readiness_title';
  static const favoritesReadinessNone = 'favorites.readiness_none';
  static const favoritesReadinessAll = 'favorites.readiness_all';
  static const favoritesReadinessPartial = 'favorites.readiness_partial';
  static const favoritesReadyLabel = 'favorites.ready_label';
  static const favoritesReadyToCookNow = 'favorites.ready_to_cook_now';
  static const favoritesMissingPrefix = 'favorites.missing_prefix';
  static const favoritesMissingMore = 'favorites.missing_more';
  static const favoritesEmptyTitle = 'favorites.empty_title';
  static const favoritesEmptySubtitle = 'favorites.empty_subtitle';

  // Kitchen feature keys
  static const kitchenTitle = 'kitchen.title';
  static const kitchenItemsInHome = 'kitchen.items_in_home';
  static const kitchenAddIngredient = 'kitchen.add_ingredient';
  static const kitchenSearchHint = 'kitchen.search_hint';
  static const kitchenRegisteredIngredients = 'kitchen.registered_ingredients';
  static const kitchenSortedByLocation = 'kitchen.sorted_by_location';
  static const kitchenEmptyMessage = 'kitchen.empty_message';
  static const kitchenEmptyTitle = 'kitchen.empty_title';
  static const kitchenEmptySubtitle = 'kitchen.empty_subtitle';
  static const kitchenEmptyCta = 'kitchen.empty_cta';
  static const kitchenDeletedMessage = 'kitchen.deleted_message';
  static const kitchenSmartTipTitle = 'kitchen.smart_tip_title';
  static const kitchenSmartTipBadge = 'kitchen.smart_tip_badge';
  static const kitchenSmartTipBody = 'kitchen.smart_tip_body';
  static const kitchenLocFridge = 'kitchen.loc_fridge';
  static const kitchenLocFreezer = 'kitchen.loc_freezer';
  static const kitchenLocPantry = 'kitchen.loc_pantry';
  static const kitchenLocKitchen = 'kitchen.loc_kitchen';
  static const kitchenCatVegetables = 'kitchen.cat_vegetables';
  static const kitchenCatPoultry = 'kitchen.cat_poultry';
  static const kitchenCatMeats = 'kitchen.cat_meats';
  static const kitchenCatSeafood = 'kitchen.cat_seafood';
  static const kitchenCatDairy = 'kitchen.cat_dairy';
  static const kitchenCatStaples = 'kitchen.cat_staples';
  static const kitchenCatBakery = 'kitchen.cat_bakery';
  static const kitchenCatOils = 'kitchen.cat_oils';
  static const kitchenCatSpices = 'kitchen.cat_spices';
  static const kitchenExpiryQuickTomorrow = 'kitchen.expiry_quick_tomorrow';
  static const kitchenExpiryQuick3Days = 'kitchen.expiry_quick_3_days';
  static const kitchenExpiryQuick1Week = 'kitchen.expiry_quick_1_week';
  static const kitchenExpiryQuick2Weeks = 'kitchen.expiry_quick_2_weeks';
  static const kitchenExpiryExpired = 'kitchen.expiry_expired';
  static const kitchenExpiryToday = 'kitchen.expiry_today';
  static const kitchenExpiryTomorrow = 'kitchen.expiry_tomorrow';
  static const kitchenExpiryInDays = 'kitchen.expiry_in_days';

  // Auth feature keys
  static const authWelcomeTitle = 'auth.welcome_title';
  static const authWelcomeSubtitle = 'auth.welcome_subtitle';
  static const authLoginTab = 'auth.login_tab';
  static const authRegisterTab = 'auth.register_tab';
  static const authSignupSuccess = 'auth.signup_success';
  static const authLoginSuccess = 'auth.login_success';
  static const authFamilyNameLabel = 'auth.family_name_label';
  static const authFamilyNameHint = 'auth.family_name_hint';
  static const authEnterNameError = 'auth.enter_name_error';
  static const authEmailLabel = 'auth.email_label';
  static const authPasswordLabel = 'auth.password_label';
  static const authConfirmPasswordLabel = 'auth.confirm_password_label';
  static const authForgotPassword = 'auth.forgot_password';
  static const authLoginCta = 'auth.login_cta';
  static const authRegisterCta = 'auth.register_cta';
  static const authOrContinueWith = 'auth.or_continue_with';
  static const authContinueWithGoogle = 'auth.continue_with_google';
  static const authOneAccountTitle = 'auth.one_account_title';
  static const authOneAccountBody = 'auth.one_account_body';
  static const authResetStepBadge = 'auth.reset_step_badge';
  static const authResetEmailTitle = 'auth.reset_email_title';
  static const authResetEmailSubtitle = 'auth.reset_email_subtitle';
  static const authResetSendCodeCta = 'auth.reset_send_code_cta';
  static const authResetRememberedPrompt = 'auth.reset_remembered_prompt';
  static const authResetBackToLogin = 'auth.reset_back_to_login';
  static const authResetOtpTitle = 'auth.reset_otp_title';
  static const authResetOtpSubtitle = 'auth.reset_otp_subtitle';
  static const authResetOtpLabel = 'auth.reset_otp_label';
  static const authResetOtpIncompleteError = 'auth.reset_otp_incomplete_error';
  static const authResetResendHint = 'auth.reset_resend_hint';
  static const authResetResendCta = 'auth.reset_resend_cta';
  static const authResetResendCountdown = 'auth.reset_resend_countdown';
  static const authResetVerifyCta = 'auth.reset_verify_cta';
  static const authResetChangeEmail = 'auth.reset_change_email';
  static const authResetNewPassTitle = 'auth.reset_new_pass_title';
  static const authResetNewPassSubtitle = 'auth.reset_new_pass_subtitle';
  static const authResetNewPassLabel = 'auth.reset_new_pass_label';
  static const authResetPassRule = 'auth.reset_pass_rule';
  static const authResetSavePassCta = 'auth.reset_save_pass_cta';
  static const authResetCodeSentSuccess = 'auth.reset_code_sent_success';
  static const authResetCodeVerifiedSuccess =
      'auth.reset_code_verified_success';
  static const authResetPasswordUpdatedSuccess =
      'auth.reset_password_updated_success';

  // Onboarding feature keys
  static const onboardingBrandName = 'onboarding.brand_name';
  static const onboardingHeadlinePrefix = 'onboarding.headline_prefix';
  static const onboardingHeadlineHighlight = 'onboarding.headline_highlight';
  static const onboardingSubtitlePrefix = 'onboarding.subtitle_prefix';
  static const onboardingSubtitleSuffix = 'onboarding.subtitle_suffix';
  static const onboardingPillar1Title = 'onboarding.pillar_1_title';
  static const onboardingPillar1Subtitle = 'onboarding.pillar_1_subtitle';
  static const onboardingPillar2Title = 'onboarding.pillar_2_title';
  static const onboardingPillar2Subtitle = 'onboarding.pillar_2_subtitle';
  static const onboardingPillar3Title = 'onboarding.pillar_3_title';
  static const onboardingPillar3Subtitle = 'onboarding.pillar_3_subtitle';
  static const onboardingStartNow = 'onboarding.start_now';
  static const onboardingMadeWithLove = 'onboarding.made_with_love';
  static const onboardingSampleMeal = 'onboarding.sample_meal';
  static const onboardingSampleMealMeta = 'onboarding.sample_meal_meta';
  static const onboardingSampleMealCost = 'onboarding.sample_meal_cost';
  static const onboardingMissingCostLabel = 'onboarding.missing_cost_label';

  // Household Setup keys
  static const setupTitle = 'setup.title';
  static const setupStepProgress = 'setup.step_progress';
  static const setupHouseNameLabel = 'setup.house_name_label';
  static const setupHouseNameHint = 'setup.house_name_hint';
  static const setupFamilySizeHint = 'setup.family_size_hint';
  static const setupDailyBudgetTitle = 'setup.daily_budget_title';
  static const setupPickBudgetPlaceholder = 'setup.pick_budget_placeholder';
  static const setupBudgetEgpFull = 'setup.budget_egp_full';
  static const setupBudgetEgpShort = 'setup.budget_egp_short';
  static const setupPreferredMealsTitle = 'setup.preferred_meals_title';
  static const setupDislikedSectionTitle = 'setup.disliked_section_title';
  static const setupSaveAndStart = 'setup.save_and_start';
  static const setupSaveSuccess = 'setup.save_success';
  static const setupIncompleteError = 'setup.incomplete_error';
  static const setupCatCasseroles = 'setup.cat_casseroles';
  static const setupCatChicken = 'setup.cat_chicken';
  static const setupCatBudget = 'setup.cat_budget';
  static const setupCatTraditional = 'setup.cat_traditional';
  static const setupCatQuick = 'setup.cat_quick';
  static const setupCatMeat = 'setup.cat_meat';

  // Recipe Details keys
  static const recipeMatchBadge = 'recipe_details.match_badge';
  static const recipeTimeCategory = 'recipe_details.time_category';
  static const recipeMissingCostTitle = 'recipe_details.missing_cost_title';
  static const recipeEgpAmount = 'recipe_details.egp_amount';
  static const recipeSavedFromPantry = 'recipe_details.saved_from_pantry';
  static const recipeAvailableRatio = 'recipe_details.available_ratio';
  static const recipeServingsTitle = 'recipe_details.servings_title';
  static const recipeServingsSubtitle = 'recipe_details.servings_subtitle';
  static const recipeServingsCount = 'recipe_details.servings_count';
  static const recipeIngredientsTitle = 'recipe_details.ingredients_title';
  static const recipeAddMissingToShopping =
      'recipe_details.add_missing_to_shopping';
  static const recipeInShoppingList = 'recipe_details.in_shopping_list';
  static const recipeAvailableStatus = 'recipe_details.available_status';
  static const recipeMissingStatus = 'recipe_details.missing_status';
  static const recipePartialPantryHint = 'recipe_details.partial_pantry_hint';
  static const recipeOptionalBadge = 'recipe_details.optional_badge';
  static const recipeSubstitutePrefix = 'recipe_details.substitute_prefix';
  static const recipeNotesTitle = 'recipe_details.notes_title';
  static const recipeAddNoteBtn = 'recipe_details.add_note_btn';
  static const recipeNotesEmpty = 'recipe_details.notes_empty';
  static const recipeNoteHint = 'recipe_details.note_hint';
  static const recipeSaveBtn = 'recipe_details.save_btn';
  static const recipeCookedTodayBtn = 'recipe_details.cooked_today_btn';
  static const recipeCookedTodayDone = 'recipe_details.cooked_today_done';
  static const recipeCookedTodaySuccess = 'recipe_details.cooked_today_success';
  static const recipeStartCookingBtn = 'recipe_details.start_cooking_btn';
  static const recipeMissingCookTitle = 'recipe_details.missing_cook_title';
  static const recipeMissingCookMessage = 'recipe_details.missing_cook_message';
  static const recipeMissingCookConfirm = 'recipe_details.missing_cook_confirm';
  static const recipeMissingCookCancel = 'recipe_details.missing_cook_cancel';
  static const recipeCookingModeSoon = 'recipe_details.cooking_mode_soon';
  static const recipeShoppingListSoon = 'recipe_details.shopping_list_soon';
  static const recipeNoMissingItems = 'recipe_details.no_missing_items';
  static const recipeDeductPantryTitle = 'recipe_details.deduct_pantry_title';
  static const recipeDeductPantryMessage =
      'recipe_details.deduct_pantry_message';
  static const recipeDeductPantryConfirm =
      'recipe_details.deduct_pantry_confirm';
  static const recipeDeductPantrySkip = 'recipe_details.deduct_pantry_skip';
  static const recipeDeductPantrySuccess =
      'recipe_details.deduct_pantry_success';
  static const recipeQuickNoteTitle = 'recipe_details.quick_note_title';
  static const recipeQuickNoteSubtitle = 'recipe_details.quick_note_subtitle';
  static const recipeQuickNoteSkip = 'recipe_details.quick_note_skip';
  static const recipeQuickNoteSavedSuccess =
      'recipe_details.quick_note_saved_success';
  static const recipeQuickNoteChipLoved = 'recipe_details.quick_note_chip_loved';
  static const recipeQuickNoteChipLessSalt =
      'recipe_details.quick_note_chip_less_salt';
  static const recipeQuickNoteChipMoreOven =
      'recipe_details.quick_note_chip_more_oven';
  static const recipeQuickNoteChipPerfect =
      'recipe_details.quick_note_chip_perfect';
  static const recipeHasNoteBadge = 'recipe_details.has_note_badge';

  // Shopping List keys
  static const shoppingTitle = 'shopping.title';
  static const shoppingSubtitle = 'shopping.subtitle';
  static const shoppingCountBadge = 'shopping.count_badge';
  static const shoppingRemainingTotalTitle = 'shopping.remaining_total_title';
  static const shoppingCheckedSummary = 'shopping.checked_summary';
  static const shoppingTapHint = 'shopping.tap_hint';
  static const shoppingMoveToPantryBtn = 'shopping.move_to_pantry_btn';
  static const shoppingSelectFirstError = 'shopping.select_first_error';
  static const shoppingMovedSuccess = 'shopping.moved_success';
  static const shoppingAddedFromRecipe = 'shopping.added_from_recipe';
  static const shoppingEmptyTitle = 'shopping.empty_title';
  static const shoppingEmptySubtitle = 'shopping.empty_subtitle';

  // Meal History keys
  static const mealHistoryTitle = 'meal_history.title';
  static const mealHistorySubtitle = 'meal_history.subtitle';
  static const mealHistoryLast7Days = 'meal_history.last_7_days';
  static const mealHistoryWeeklySpent = 'meal_history.weekly_spent';
  static const mealHistoryAvgWithinBudget = 'meal_history.avg_within_budget';
  static const mealHistoryAvgOverBudget = 'meal_history.avg_over_budget';
  static const mealHistoryBudgetLabel = 'meal_history.budget_label';
  static const mealHistorySmartInsight = 'meal_history.smart_insight';
  static const mealHistoryLoggedMealsHeader = 'meal_history.logged_meals_header';
  static const mealHistoryTodayBadge = 'meal_history.today_badge';
  static const mealHistoryYesterdayBadge = 'meal_history.yesterday_badge';
  static const mealHistoryCardMeta = 'meal_history.card_meta';
  static const mealHistoryViewBtn = 'meal_history.view_btn';
  static const mealHistoryOfflineSubtitle = 'meal_history.offline_subtitle';
  static const mealHistoryEmptyTitle = 'meal_history.empty_title';
  static const mealHistoryEmptySubtitle = 'meal_history.empty_subtitle';

  // Cooking Mode keys
  static const cookingModeTitle = 'cooking_mode.title';
  static const cookingModeStepBadge = 'cooking_mode.step_badge';
  static const cookingModeStepPill = 'cooking_mode.step_pill';
  static const cookingModeStepMinutes = 'cooking_mode.step_minutes';
  static const cookingModeTimerLabel = 'cooking_mode.timer_label';
  static const cookingModeTimerStart = 'cooking_mode.timer_start';
  static const cookingModeTimerPause = 'cooking_mode.timer_pause';
  static const cookingModeTimerReset = 'cooking_mode.timer_reset';
  static const cookingModeTimerDone = 'cooking_mode.timer_done';
  static const cookingModeIngredientsTitle = 'cooking_mode.ingredients_title';
  static const cookingModePrevBtn = 'cooking_mode.prev_btn';
  static const cookingModeNextBtn = 'cooking_mode.next_btn';
  static const cookingModeFinishBtn = 'cooking_mode.finish_btn';
  static const cookingModeFinishSuccess = 'cooking_mode.finish_success';
  static const cookingModeLastNotePrefix = 'cooking_mode.last_note_prefix';

  // Notification Center keys
  static const notificationsCenterTitle = 'notifications.center_title';
  static const notificationsCenterSubtitle = 'notifications.center_subtitle';
  static const notificationsReminderActive = 'notifications.reminder_active';
  static const notificationsReminderPaused = 'notifications.reminder_paused';
  static const notificationsReminderPausedHint =
      'notifications.reminder_paused_hint';
  static const notificationsManageSettings = 'notifications.manage_settings';
  static const notificationsExpirySectionTitle =
      'notifications.expiry_section_title';
  static const notificationsExpiryExpired = 'notifications.expiry_expired';
  static const notificationsExpiryToday = 'notifications.expiry_today';
  static const notificationsExpiryTomorrow = 'notifications.expiry_tomorrow';
  static const notificationsExpiryDaysLeft = 'notifications.expiry_days_left';
  static const notificationsRescueWithRecipe =
      'notifications.rescue_with_recipe';
  static const notificationsCheckInKitchen = 'notifications.check_in_kitchen';
  static const notificationsTodayPickTitle = 'notifications.today_pick_title';
  static const notificationsTodayPickOpen = 'notifications.today_pick_open';
  static const notificationsAllClearTitle = 'notifications.all_clear_title';
  static const notificationsAllClearSubtitle =
      'notifications.all_clear_subtitle';
  static const notificationsDismissAll = 'notifications.dismiss_all';
  static const notificationsCookedTodayTitle =
      'notifications.cooked_today_title';
  static const notificationsCookedTodaySubtitle =
      'notifications.cooked_today_subtitle';
  static const notificationsLeftoverExpiringHint =
      'notifications.leftover_expiring_hint';
  static const notificationsRescueForTomorrow =
      'notifications.rescue_for_tomorrow';
  static const notificationsRescueDinnerOrFreeze =
      'notifications.rescue_dinner_or_freeze';

  /// Translates DB Arabic category values (`اقتصادي`, `فراخ`, ...) to the active locale.
  static String translateCategory(String dbCategory) {
    switch (dbCategory) {
      case 'الكل':
        return commonAll.tr();
      case 'اقتصادي':
        return categoryBudget.tr();
      case 'فراخ':
        return categoryChicken.tr();
      case 'طواجن':
        return categoryCasseroles.tr();
      case 'سريع':
        return categoryQuick.tr();
      case 'لحوم':
        return categoryMeat.tr();
      case 'شعبي':
        return categoryTraditional.tr();
      case 'خضار':
        return kitchenCatVegetables.tr();
      case 'دواجن':
        return kitchenCatPoultry.tr();
      case 'أسماك':
        return kitchenCatSeafood.tr();
      case 'ألبان وبيض':
        return kitchenCatDairy.tr();
      case 'أساسيات وبقوليات':
        return kitchenCatStaples.tr();
      case 'مخبوزات':
        return kitchenCatBakery.tr();
      case 'زيوت وصلصات':
        return kitchenCatOils.tr();
      case 'توابل':
        return kitchenCatSpices.tr();
      default:
        return dbCategory;
    }
  }

  static String translateStorageLocation(String dbLocation) {
    switch (dbLocation) {
      case 'درج الثلاجة':
        return kitchenLocFridge.tr();
      case 'الفريزر':
        return kitchenLocFreezer.tr();
      case 'دولاب الخزين':
        return kitchenLocPantry.tr();
      case 'المطبخ':
        return kitchenLocKitchen.tr();
      default:
        return dbLocation;
    }
  }
}
