class ApiEndpoints {
  static const String baseUrl = 'https://fitnessday.tech/api';

  /// Socket.IO connects to the root — no /api prefix.
  static const String socketUrl = 'https://fitnessday.tech';

  // ── User Chat ─────────────────────────────────────────────────────────────
  static const String openChat = '/chat/open';
  static const String getChats = '/chat';
  static String getChatMessages(String conversationId) => '/chat/$conversationId/messages';
  /// `POST /chat/:conversationId/media` — multipart/form-data, field: `chat-media`
  static String sendChatMedia(String conversationId) => '/chat/$conversationId/media';

  // ── Specialist Chat ───────────────────────────────────────────────────────
  static const String specialistChats = '/specialist/chat';
  static String openSpecialistChat(String userId) => '/specialist/chat/$userId/open';
  static String getSpecialistChatMessages(String conversationId) => '/specialist/chat/$conversationId/messages';
  static String sendSpecialistChatMedia(String conversationId) => '/specialist/chat/$conversationId/media';

  static const String userSignup = '/auth/user/signup';
  static const String userVerifyOtp = '/auth/user/verify-otp';
  /// Unified sign-in for every account. The server resolves the role from the
  /// phone number and returns it as `data.type` (`user` | `specialist`).
  static const String signin = '/auth/signin';
  static const String specialistSignin = '/auth/specialist/signin';
  static const String specialistSignout = '/auth/specialist/signout';
  static const String specialistHome = '/specialist-home';
  static const String specialistProfile = '/specialist/my-profile';
  static const String updateSpecialistProfile = '/specialist/update-my-profile';
  static const String specialistClients = '/specialist/clients';
  static const String specialistDailyTasks = '/specialist/daily-tasks';
  static const String specialistAssessmentHistory = '/specialist/assessment-history';
  static const String specialistNotifications = '/specialist/notifications';
  static String specialistNotificationRead(String notificationId) =>
      '/specialist/notifications/$notificationId/read';
  static const String notifications = '/notifications';
  static String notificationRead(String notificationId) => '/notifications/$notificationId/read';
  static String specialistAssessmentDetails(String id) => '/specialist/assessment-history/details/$id';
  static String startSpecialistAssessment(String id) => '/specialist/assessment-history/$id/start';
  static String finishSpecialistAssessment(String id) => '/specialist/assessment-history/$id/finish';
  static String updateSpecialistAssessmentGoal(String id) => '/specialist/assessment-history/$id/goal';
  // The specialist's notes about the client for one visit. Written here, read
  // by the admin dashboard — the client's own app never receives them.
  static String updateSpecialistAssessmentClientNotes(String id) =>
      '/specialist/assessment-history/$id/client-notes';
  static String updateSpecialistAssessmentHealthReport(String id) => '/specialist/assessment-history/$id/health-report';
  static String updateSpecialistAssessmentPlan(String assessmentId, int dayNumber) =>
      '/specialist/assessments/$assessmentId/days/$dayNumber/plan';
  static String addSpecialistDayMeal(String assessmentId, int dayNumber) =>
      '/specialist/assessments/$assessmentId/days/$dayNumber/meals';
  static String updateSpecialistDayMeal(String assessmentId, int dayNumber, String mealId) =>
      '/specialist/assessments/$assessmentId/days/$dayNumber/meals/$mealId';
  static String addSpecialistDayWorkout(String assessmentId, int dayNumber) =>
      '/specialist/assessments/$assessmentId/days/$dayNumber/workouts';
  static String updateSpecialistDayWorkout(String assessmentId, int dayNumber, String workoutItemId) =>
      '/specialist/assessments/$assessmentId/days/$dayNumber/workouts/$workoutItemId';
  static String addSpecialistDayActivity(String assessmentId, int dayNumber) =>
      '/specialist/assessments/$assessmentId/days/$dayNumber/activities';
  static String updateSpecialistDayActivity(String assessmentId, int dayNumber, String activityItemId) =>
      '/specialist/assessments/$assessmentId/days/$dayNumber/activities/$activityItemId';
  static const String specialistMealCategories = '/specialist/assessments/meal-categories';
  static String specialistMealTemplates(String categoryId) =>
      '/specialist/assessments/meal-templates?mealCategoryId=$categoryId';
  static const String specialistActivities = '/specialist/assessments/activities';
  static const String specialistExercises = '/specialist/assessments/exercises';

  // Programs — dashboard-authored plan templates a specialist applies onto a
  // visit. The picker reads /specialist/programs; the write is an *assessment*
  // endpoint, because what it changes is the visit's plan.
  static const String specialistPrograms = '/specialist/programs';
  static String specialistProgramWeeks(String programId) =>
      '/specialist/programs/$programId/weeks';
  static String applyProgramToAssessment(String assessmentId) =>
      '/specialist/assessments/$assessmentId/apply-program';
  static String specialistClientProfile(String userId) => '/specialist/clients/$userId/profile';
  static String specialistClientUpcomingAssessments(String userId) => '/specialist/clients/$userId/assessments/upcoming';
  static String specialistClientPreviousAssessments(String userId) => '/specialist/clients/$userId/assessments/previous';
  static String specialistClientProgress(String userId) => '/specialist/clients/$userId/progress';
  static const String forgotPasswordSendOtp = '/auth/forgot-password/send-otp';
  static const String forgotPasswordVerifyOtp = '/auth/forgot-password/verify-otp';
  static const String forgotPasswordReset = '/auth/forgot-password/reset';
  static const String forgotPasswordResendOtp = '/auth/forgot-password/resend-otp';
  static const String userResendOtp = '/auth/user/resend-otp';
  static const String userLookups = '/lookups/user';
  static const String healthQuestions = '/health-questions';
  static const String completePersonalData = '/users/complete-personal-data';
  static const String submitHealthAnswers = '/users/submit-health-answers';
  static const String usersProfile = '/users/my-profile';
  static const String updateUsersProfile = '/users/update-my-profile';
  static const String usersNotificationsToggle = '/users/notifications/toggle';
  static const String usersLang = '/users/lang';
  static const String changePassword = '/users/change-password';
  static const String changePhoneRequestOtp = '/users/change-phone/request-otp';
  static const String changePhoneVerifyOtp = '/users/change-phone/verify-otp';
  static const String userSignout = '/auth/signout';
  static const String deleteAccount = '/users/delete-account';
  static const String authRefresh = '/auth/refresh';
  static const String socialAuth = '/auth/social';
  static const String dietPlan = '/diet-plan';
  static const String mealDetails = '/diet-plan/meals';

  static String mealDetailsNew(String assessmentId, int dayNumber, String mealId) =>
      '/diet-plan/assessment/$assessmentId/days/$dayNumber/meals/$mealId';
  static String activityDetails(String assessmentId, int dayNumber, String activityId) =>
      '/user-activities/assessments/$assessmentId/days/$dayNumber/activities/$activityId';

  static String hydrationIncrease(String assessmentId, int dayNumber, String activityId) =>
      '/user-activities/assessments/$assessmentId/days/$dayNumber/activities/$activityId/hydration/increase';

  static String hydrationDecrease(String assessmentId, int dayNumber, String activityId) =>
      '/user-activities/assessments/$assessmentId/days/$dayNumber/activities/$activityId/hydration/decrease';
  static const String savedArticles = '/articles/saved';

  static String workoutPlanDay(int dayNumber) => '/workout-plan/days/$dayNumber/workouts';
  static String workoutDetails(String assessmentId, int dayNumber, String workoutItemId) =>
      '/workout-plan/assessments/$assessmentId/days/$dayNumber/workouts/$workoutItemId';
  static String completeWorkoutSet(String assessmentId, int dayNumber, String workoutItemId, int setNumber) =>
      '/workout-plan/assessments/$assessmentId/days/$dayNumber/workouts/$workoutItemId/sets/$setNumber/complete';
  static String dailyTasks(int dayNumber) => '/daily-tasks/days/$dayNumber';

  // Activity tracking — send progress deltas to backend.
  // The server applies these with $inc, so the payload must be the change
  // since the last acknowledged sync, never a cumulative total.
  static const String syncWalking = '/user-activities/walking/sync';
  static const String syncRunning = '/user-activities/running/sync';

  // ── Challenges & achievements ─────────────────────────────────────────────
  //
  // A **second, separate** ledger from the plan's activity sync above. It is
  // open to every signed-in user — no subscription, no assessment — so it
  // cannot read the plan's numbers and keeps its own. Every delta the app
  // produces goes to both: same numbers, two calls, never one derived from the
  // other.
  static const String activitySync = '/activity-sync';
  static const String activitySyncDaily = '/activity-sync/daily';

  static const String challenges = '/challenges';
  static String challengeById(String id) => '/challenges/$id';
  static String joinChallenge(String id) => '/challenges/$id/join';
  static String leaveChallenge(String id) => '/challenges/$id/leave';

  static const String achievements = '/achievements';
  static const String achievementsDaily = '/achievements/daily';

  // Store / Market
  static const String storeHome = '/store/home';
  static const String storeProducts = '/products';
  static String storeProductById(String id) => '/products/$id';
  static const String storePlans = '/plans';
  static String storePlanById(String id) => '/plans/$id';
  static const String storeFavorites = '/favorites';

  // Cart
  static const String cart = '/cart';
  // The line is identified by the item id in the path:
  //   PATCH  /cart/items/:itemIdentity  — body { quantity } (absolute)
  //   DELETE /cart/items/:itemIdentity  — no body
  static String cartItem(String itemIdentity) => '/cart/items/$itemIdentity';
  static const String cartCheckout = '/cart/checkout';
  /// Where relative media paths live. Order items are snapshots taken at
  /// checkout and the contract shows them as relative (`products/whey.jpg`),
  /// while other endpoints return absolute URLs — [resolveMediaUrl] copes with
  /// either.
  static const String mediaBaseUrl = 'https://fitnessday.tech/uploads';

  /// Returns [path] untouched when it is already absolute, otherwise hangs it
  /// off [mediaBaseUrl].
  static String? resolveMediaUrl(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    final String trimmed = path.trim();
    if (trimmed.startsWith('http')) return trimmed;
    return '$mediaBaseUrl/${trimmed.replaceFirst(RegExp(r'^/+'), '')}';
  }

  static const String orders = '/orders';
  static String orderById(String orderIdentity) => '/orders/$orderIdentity';

  /// Cart + unpaid-order counts for the badges. Cheap enough to call on every
  /// app open.
  static const String orderCounters = '/orders/counters';

  static String applyOrderCoupon(String orderIdentity) =>
      '/orders/$orderIdentity/coupon';
  static String editOrderDelivery(String orderIdentity) =>
      '/orders/$orderIdentity/delivery';

  // Payments (Paymob)
  //
  // Both take no body — the charged amount is read from the stored order, so
  // the app cannot influence the price.
  static String initiatePaymobPayment(String orderIdentity) =>
      '/payments/paymob/orders/$orderIdentity/initiate';
  static String paymobPaymentStatus(String orderIdentity) =>
      '/payments/paymob/orders/$orderIdentity/status';

  /// Paymob sends the buyer here once they are done. The payment WebView
  /// watches for this path and closes as soon as it is hit — the page itself
  /// returns JSON, not something a buyer should ever see.
  ///
  /// Matched against the full URL, so it keeps the `/api` prefix that the rest
  /// of the constants here leave to the Dio base URL.
  static const String paymobReturnPath = '/api/payments/paymob/return';

  // Assessments
  static const String userProgress = '/assessments/progress';
  static const String userAssessments = '/user-assessments';
  static const String assessmentChangeRequests = '/assessment-change-requests';
  static String assessmentDetails(String assessmentId) => '/user-assessments/$assessmentId/details';
  
  // Lookups
  static const String branches = '/lookups/branches';

  // Addresses
  static const String addresses = '/addresses';
  static String addressById(String id) => '/addresses/$id';

  // Daily check-in, points & reward coupons
  //
  // The cycle, the streak and the per-day point values are all server-owned and
  // recomputed on every request — the app never derives them from stored dates.
  // A day rolls over at 00:00 **UTC** for every user.
  static const String dailyCheckInStatus = '/daily-check-in/status';
  static const String dailyCheckInClaim = '/daily-check-in/claim';
  static const String dailyCheckInCalendar = '/daily-check-in/calendar';

  static const String pointsRewards = '/points/rewards';
  static String redeemPointsReward(String rewardId) =>
      '/points/rewards/$rewardId/redeem';
  static const String pointsRedemptions = '/points/redemptions';
}
