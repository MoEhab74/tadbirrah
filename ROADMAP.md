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
- [ ] Grow catalog from 36 recipes / 86 ingredients to **60–80+ authentic Egyptian home-cooked recipes** across all 6 categories (`اقتصادي`, `فراخ`, `لحوم`, `شعبي`, `طواجن`, `سريع`) + add any missing ingredients with realistic EGP prices and `default_unit`s.

### 2. Real Food Images for Every Recipe
- [ ] Upload compressed **WebP** images for every recipe to a public **Supabase Storage** bucket (e.g. `recipe-images`) and update `recipes.image_url` in `seed.sql`.

### 3. Cooking Notes UX Upgrade
- [ ] **In-Cooking Banner:** Show the latest personal note inside `CookingModeView` (e.g., *"💡 ملاحظتك المرة اللي فاتت: ..."*).
- [ ] **Post-Cooking Quick Note Prompt:** After finishing `CookingMode` or tapping *"طبختها النهارده"*, offer a lightweight prompt *"تسيب ملاحظة للمرة الجاية؟"* with 1-tap quick chips (e.g., *"الأولاد حبوها"*, *"محتاجة ملح أقل"*, *"وقت أطول في الفرن"*).
- [ ] **Note Indicator Badge:** Show a small note icon on `FavoriteRecipeCard` / `MealHistoryCard` when a recipe has saved notes.

### 4. Local Notifications & Notification Center (App Soul)
- [ ] Integrate `flutter_local_notifications` + `timezone` for daily lunch reminders using `households.notifications_enabled` and `households.reminder_time` with rotating warm Egyptian Arabic copy.
- [ ] Add a **Reminder Time Picker** in `FamilyAppSettingsCard` to customize the reminder time.
- [ ] Wire the **Top Bar Notification Bell** (`FamilyTopBar.onNotificationsTap`) to open a smart Notification Center sheet (daily reminder status, expiring pantry alerts, today's top pick).

### 5. Smart Pantry Enhancements
- [ ] **Optional Auto-Deduct After Cooking:** When finishing `CookingMode` or logging *"طبختها النهارده"*, ask *"نخصم المكونات اللي استخدمتها من مطبخك؟"* and deduct scaled quantities from `pantry_items`.
- [ ] **Expiry Date UI + Rescue Boost:** Expose `expiry_date` picker in `AddKitchenIngredientBottomSheet` and expiring-soon badge on `KitchenIngredientCard`; trigger expiry notifications and boost recipes using expiring ingredients in `RecipeRecommendationEngine`.

### 6. Household Offline Cache & Name Editing
- [ ] Cache `HouseholdModel` in Drift (`AppDatabase`) so the app loads the real household profile (name, budget, family size, preferences) completely offline.
- [ ] Allow editing the **Household Name** in `FamilyBasicsCard`.

### 7. Forgot Password SMTP Activation (Final Wrap-Up)
- [ ] Finish Brevo Transactional SMTP activation / fresh `xsmtpsib-...` SMTP key in Supabase → **Emails → SMTP Settings** and end-to-end test the OTP email delivery.
