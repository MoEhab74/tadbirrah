# Tadbirrah (تدبيرة) — Remaining Roadmap

> Product focus: Answering *"هناكل إيه النهارده؟ وبكام؟"* quickly without decision fatigue (intentionally **no** generic "All Recipes / Search" catalog screen).

---

## Completed Today
- [x] **Core Bug Fixes & Engine Refinements:** Unified pantry math + metric unit conversion (`جم`↔`كيلو`, `مل`↔`لتر`), cross-tab state sync, Home carousel bounds, shopping badge reset on logout, Drift `expiryDate` column, offline favorites caching, preserved temporary servings on Recipe Details, and 4 passing tests.
- [x] **Family Voting UX:** Celebration dialog with `confetti` + direct navigation to `RecipeDetailsView`, opening Voting tab directly from Home, and **Shuffle Options** (`تبديل الاختيارات`) button.
- [x] **Forgot Password (Flutter Side):** Full 3-step OTP flow with `pinput` (`resetPasswordForEmail` → `verifyOTP` → `updateUser`).
- [x] **Polish & Cleanup:** Localized remaining hardcoded strings (303/303 AR/EN parity), `isClosed` guards, 24h catalog background refresh, and removed unused `Dio` boilerplate (saved as global skill `flutter-dio-networking`).

---

## Next Up (Prioritized)

### 1. Expand Egyptian Recipes & Ingredients (`supabase/seed.sql`)
- [x] Grow catalog from 36 recipes / 86 ingredients to **80 authentic Egyptian & everyday home-cooked recipes** and **115 ingredients** across all 6 categories (`اقتصادي`, `فراخ`, `لحوم`, `شعبي`, `طواجن`, `سريع`) with realistic EGP prices and `default_unit`s.

### 2. Real Food Images for Every Recipe
- [x] Generated and compressed **80/80 custom AI Egyptian food photos** (`800×600`, ~110 KB each) in `supabase/recipe_images/`, built unified `AppRecipeImage` with `AppShimmer` loading + default fallback across all screens, and wired all 80 `recipes.image_url` links to public Supabase Storage bucket `recipe-images` in `seed.sql`.

### 3. Cooking Notes UX Upgrade
- [x] **In-Cooking Banner:** Show the latest personal note inside `CookingModeView` (e.g., *"💡 ملاحظتك المرة اللي فاتت: ..."*).
- [x] **Post-Cooking Quick Note Prompt:** After finishing `CookingMode` or tapping *"طبختها النهارده"*, offer a lightweight prompt *"تسيب ملاحظة للمرة الجاية؟"* with 1-tap quick chips (e.g., *"الأولاد حبوها"*, *"محتاجة ملح أقل"*, *"وقت أطول في الفرن"*).
- [x] **Note Indicator Badge:** Show a small note icon on `FavoriteRecipeCard` / `MealHistoryCard` when a recipe has saved notes.

### 4. Local Notifications & Notification Center (App Soul)
- [x] Integrated `flutter_local_notifications` + `timezone` + `flutter_timezone` with dynamic 7-day personalized lunch reminders (`NotificationSchedulerService`), automatic pantry expiry rescue alerts (`findBestRescueRecipeForIngredient`), and deep-link tap routing (`NotificationNavigationHandler`).
- [x] Added **Reminder Time Picker** in `FamilyAppSettingsCard` to customize `households.reminder_time` and reschedule automatically.
- [x] Wired the **Top Bar Notification Bell** (`FamilyTopBar`) with a live expiring-items badge and dedicated full-screen `NotificationsView` (daily reminder status, expiring pantry alerts with 1-tap rescue recipes, today's top pick).
- [ ] *(Phase 2 — Optional Server Push)* Firebase FCM + Supabase `device_tokens` / `notifications` + Edge Function for backend broadcasts & seasonal pushes.

### 5. Smart Pantry Enhancements
- [x] **Optional Auto-Deduct After Cooking:** When finishing `CookingMode` or logging *"طبختها النهارده"*, ask *"نخصم المكونات اللي استخدمتها من مطبخك؟"* and deduct scaled quantities from `pantry_items`.
- [x] **Expiry Date UI + Rescue Boost (تاريخ الصلاحية وإنقاذ الأكل قبل ما يبوظ):**
  - **Add/Edit Picker:** Quick-select expiry chips (*"بكرة"*, *"بعد ٣ أيام"*, *"بعد أسبوع"*, *"بعد أسبوعين"*) + calendar date picker + clear button in `AddKitchenIngredientBottomSheet`.
  - **Expiring Badge in My Kitchen:** Warning badges on `KitchenIngredientCard` for expired (*"منتهي الصلاحية"*) and expiring-soon ≤ 3 days (*"ينتهي النهارده"*, *"قرب ينتهي • باقي يومين"*) + expiring-first sorting in `KitchenState`.
  - **Rescue Boost in Recommendations:** Boost recipes using expiring pantry ingredients in `RecipeRecommendationEngine` (+ rescue badge *"بتنقذ: ..."* on `RecipeSuggestionCard`) + `findBestRescueRecipeForIngredient()` ready for Section 4 notifications.
  - *(Note: Expiry Push Notifications will be wired in Section 4 — Local Notifications & Notification Center.)*

### 6. Household Offline Cache & Name Editing
- [x] Cache `HouseholdModel` in Drift (`AppDatabase`) so the app loads the real household profile (name, budget, family size, preferences) completely offline.
- [x] Allow editing the **Household Name** in `FamilyBasicsCard`.

### 7. Forgot Password SMTP Activation (Final Wrap-Up)
- [ ] Finish Brevo Transactional SMTP activation / fresh `xsmtpsib-...` SMTP key in Supabase → **Emails → SMTP Settings** and end-to-end test the OTP email delivery.
