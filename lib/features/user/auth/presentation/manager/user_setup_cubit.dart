import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fitness_day/core/cache/app_cache.dart';
import 'package:fitness_day/core/errors/failures.dart';
import 'package:fitness_day/core/network/api_result.dart';
import 'package:fitness_day/features/user/auth/domain/entities/onboarding_name.dart';
import 'package:fitness_day/features/user/auth/domain/entities/profile_validation_key.dart';
import 'package:fitness_day/features/user/auth/data/models/user_lookups_model.dart';
import 'package:fitness_day/features/user/auth/data/models/complete_personal_data_models.dart';
import 'package:fitness_day/features/user/auth/data/models/submit_health_answers_models.dart';
import 'package:fitness_day/features/user/auth/domain/usecases/get_user_lookups_usecase.dart';
import 'package:fitness_day/features/user/auth/domain/usecases/complete_personal_data_usecase.dart';
import 'package:fitness_day/features/user/auth/domain/usecases/get_health_questions_usecase.dart';
import 'package:fitness_day/features/user/auth/domain/usecases/submit_health_answers_usecase.dart';
import 'user_setup_state.dart';
import 'package:fitness_day/core/errors/app_error.dart';

class UserSetupCubit extends Cubit<UserSetupState> {
  final GetUserLookupsUseCase _getUserLookupsUseCase;
  final CompletePersonalDataUseCase _completePersonalDataUseCase;
  final GetHealthQuestionsUseCase _getHealthQuestionsUseCase;
  final SubmitHealthAnswersUseCase _submitHealthAnswersUseCase;
  final AppCache _appCache;

  UserSetupCubit({
    required GetUserLookupsUseCase getUserLookupsUseCase,
    required CompletePersonalDataUseCase completePersonalDataUseCase,
    required GetHealthQuestionsUseCase getHealthQuestionsUseCase,
    required SubmitHealthAnswersUseCase submitHealthAnswersUseCase,
    required AppCache appCache,
  })  : _getUserLookupsUseCase = getUserLookupsUseCase,
        _completePersonalDataUseCase = completePersonalDataUseCase,
        _getHealthQuestionsUseCase = getHealthQuestionsUseCase,
        _submitHealthAnswersUseCase = submitHealthAnswersUseCase,
        _appCache = appCache,
        super(const UserSetupInitial());

  // Cached lookups
  List<LookupItem> _goals = [];
  List<LookupItem> _activityLevels = [];
  List<LookupItem> _branches = [];

  List<LookupItem> get goals => _goals;
  List<LookupItem> get activityLevels => _activityLevels;
  List<LookupItem> get branches => _branches;

  OnboardingName _onboardingName = const OnboardingName.typedByUser();
  OnboardingName get onboardingName => _onboardingName;

  // Intermediate registration data
  String? fullName;
  String? gender;
  String? birthDate;
  double? height;
  double? weight;
  String? activityLevelId;
  String? goalId;
  String? branchId;
  
  String? dietType;
  int? dailyMeals;
  String? preferredFoods;
  String? dislikedFoods;
  String? foodAllergies;

  int? weeklyWorkouts;
  int? dailySteps;
  String? preferredExercises;
  double? dailyWorkoutHours;

  // Cached final report
  BodyReportModel? bodyReport;
  bool? isSubscribed;

  /// Called right after Sign in with Apple / Google succeeds, before the
  /// backend call, so the personal-data step skips the name field.
  void startIdentityProviderOnboarding({required String? providerName}) {
    resetForNewSignup();
    _onboardingName = OnboardingName.fromIdentityProvider(providerName);
  }

  /// Phone sign-in: the account has no provider name, so the field is shown.
  void startPhoneOnboarding() {
    _onboardingName = const OnboardingName.typedByUser();
  }

  void savePersonalData({
    required String fullName,
    required String gender,
    required String birthDate,
    required double height,
    required double weight,
    required String activityLevelId,
    required String goalId,
    required String branchId,
  }) {
    this.fullName = fullName;
    this.gender = gender;
    this.birthDate = birthDate;
    this.height = height;
    this.weight = weight;
    this.activityLevelId = activityLevelId;
    this.goalId = goalId;
    this.branchId = branchId;
  }

  void saveDietData({
    required String dietType,
    required int dailyMeals,
    required String preferredFoods,
    required String dislikedFoods,
    required String foodAllergies,
  }) {
    this.dietType = dietType;
    this.dailyMeals = dailyMeals;
    this.preferredFoods = preferredFoods;
    this.dislikedFoods = dislikedFoods;
    this.foodAllergies = foodAllergies;
  }

  void saveFitnessData({
    required int weeklyWorkouts,
    required int dailySteps,
    required String preferredExercises,
    required double dailyWorkoutHours,
  }) {
    this.weeklyWorkouts = weeklyWorkouts;
    this.dailySteps = dailySteps;
    this.preferredExercises = preferredExercises;
    this.dailyWorkoutHours = dailyWorkoutHours;
  }

  void resetForNewSignup() {
    _onboardingName = const OnboardingName.typedByUser();
    fullName = null;
    gender = null;
    birthDate = null;
    height = null;
    weight = null;
    activityLevelId = null;
    goalId = null;
    branchId = null;
    dietType = null;
    dailyMeals = null;
    preferredFoods = null;
    dislikedFoods = null;
    foodAllergies = null;
    weeklyWorkouts = null;
    dailySteps = null;
    preferredExercises = null;
    dailyWorkoutHours = null;
    bodyReport = null;
    isSubscribed = null;
    emit(const UserSetupInitial());
  }

  Future<void> fetchLookups() async {
    emit(const UserSetupLoading());
    final result = await _getUserLookupsUseCase();
    switch (result) {
      case Success(:final data):
        _goals = data.goals;
        _activityLevels = data.activityLevels;
        _branches = data.branches;
        emit(UserLookupsLoadSuccess(
          goals: data.goals,
          activityLevels: data.activityLevels,
          branches: data.branches,
        ));
      case FailureResult(:final failure):
        emit(UserSetupFailure(failure.message, error: AppError.from(failure)));
    }
  }

  Future<void> submitPersonalData() async {
    emit(const UserSetupLoading());
    final request = CompletePersonalDataRequest(
      fullName: fullName ?? '',
      gender: gender ?? 'male',
      birthDate: birthDate ?? '',
      height: height ?? 0,
      weight: weight ?? 0,
      activityLevel: activityLevelId ?? '',
      goal: goalId ?? '',
      branch: branchId ?? '',
      dietType: dietType ?? 'MIXED',
      dailyMeals: dailyMeals ?? 3,
      preferredFoods: preferredFoods ?? '',
      dislikedFoods: dislikedFoods ?? '',
      foodAllergies: foodAllergies ?? '',
      weeklyWorkouts: weeklyWorkouts ?? 3,
      dailySteps: dailySteps ?? 8000,
      preferredExercises: preferredExercises ?? '',
      dailyWorkoutHours: dailyWorkoutHours ?? 1.0,
    );

    final result = await _completePersonalDataUseCase(request);
    switch (result) {
      case Success(:final data):
        final cached = _appCache.getUser();
        final updated = cached.copyWith(
          name: fullName,
          gender: gender,
          height: height,
          weight: weight,
          goal: goalId,
          birthDate: birthDate,
        );
        await _appCache.saveUser(updated);
        // Mark the session as logged in only once onboarding is fully done —
        // otherwise closing the app mid-signup should land back on role
        // selection, not resume straight to home.
        if (data.isPersonalDataComplete && data.isSurveyComplete) {
          await _appCache.saveIsLoggedIn(true);
        }
        emit(CompletePersonalDataSuccess(data.message));
      case FailureResult(:final failure):
        // A rejected field comes back as `{message, key}`; forward the key so
        // the screen owning that input can show the message under it.
        emit(UserSetupFailure(
          failure.message,
          error: AppError.from(failure),
          fieldKey: failure is ValidationFailure
              ? ProfileValidationKey.fromApi(failure.key)
              : null,
        ));
    }
  }

  Future<void> fetchHealthQuestions() async {
    emit(const UserSetupLoading());
    final result = await _getHealthQuestionsUseCase();
    switch (result) {
      case Success(:final data):
        emit(HealthQuestionsLoadSuccess(data.data));
      case FailureResult(:final failure):
        emit(UserSetupFailure(failure.message, error: AppError.from(failure)));
    }
  }

  Future<void> submitHealthAnswers(List<HealthAnswerItem> answers) async {
    emit(const UserSetupLoading());
    final request = SubmitHealthAnswersRequest(healthAnswers: answers);
    final result = await _submitHealthAnswersUseCase(request);
    switch (result) {
      case Success(:final data):
        bodyReport = data.bodyReport;
        isSubscribed = data.isSubscribed;
        if (data.isPersonalDataComplete && data.isSurveyComplete) {
          await _appCache.saveIsLoggedIn(true);
        }
        emit(SubmitHealthAnswersSuccess(
          bodyReport: data.bodyReport,
          isSubscribed: data.isSubscribed,
          message: data.message,
        ));
      case FailureResult(:final failure):
        emit(UserSetupFailure(failure.message, error: AppError.from(failure)));
    }
  }
}
