import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fitness_day/core/cache/app_cache.dart';
import 'package:fitness_day/core/errors/failures.dart';
import 'package:fitness_day/core/network/api_result.dart';
import 'package:fitness_day/features/user/auth/data/models/complete_personal_data_models.dart';
import 'package:fitness_day/features/user/auth/data/models/user_lookups_model.dart';
import 'package:fitness_day/features/user/auth/domain/entities/onboarding_name.dart';
import 'package:fitness_day/features/user/auth/domain/repositories/user_auth_repository.dart';
import 'package:fitness_day/features/user/auth/domain/usecases/complete_personal_data_usecase.dart';
import 'package:fitness_day/features/user/auth/domain/usecases/get_health_questions_usecase.dart';
import 'package:fitness_day/features/user/auth/domain/usecases/get_user_lookups_usecase.dart';
import 'package:fitness_day/features/user/auth/domain/usecases/submit_health_answers_usecase.dart';
import 'package:fitness_day/features/user/auth/presentation/manager/user_setup_cubit.dart';
import 'package:fitness_day/features/user/auth/presentation/pages/user_info_page.dart';

// App Review guideline 4: after Sign in with Apple the app must never ask the
// user for their name — Apple already supplied it (or the user chose to hide
// it). These tests pin that contract for Apple and Google sign-ins while the
// phone sign-up keeps asking.

class _FakeAuthRepo implements UserAuthRepository {
  CompletePersonalDataRequest? lastPersonalData;

  @override
  Future<ApiResult<UserLookupsResponseModel>> getLookups() async => Success(
        const UserLookupsResponseModel(
          success: true,
          statusCode: 200,
          message: '',
          goals: [LookupItem(id: 'g', name: 'Goal', type: 'GOAL', order: 0)],
          activityLevels: [
            LookupItem(id: 'a', name: 'Active', type: 'ACTIVITY', order: 0),
          ],
          branches: [
            LookupItem(id: 'b', name: 'Branch', type: 'BRANCH', order: 0),
          ],
        ),
      );

  @override
  Future<ApiResult<CompletePersonalDataResponseModel>> completePersonalData(
    CompletePersonalDataRequest request,
  ) async {
    lastPersonalData = request;
    // A failure keeps the cubit away from AppCache — only the request matters.
    return FailureResult(const ServerFailure('stop'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _FakeCache implements AppCache {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

UserSetupCubit _cubit(_FakeAuthRepo repo) => UserSetupCubit(
      getUserLookupsUseCase: GetUserLookupsUseCase(repo),
      completePersonalDataUseCase: CompletePersonalDataUseCase(repo),
      getHealthQuestionsUseCase: GetHealthQuestionsUseCase(repo),
      submitHealthAnswersUseCase: SubmitHealthAnswersUseCase(repo),
      appCache: _FakeCache(),
    );

void _savePersonalData(UserSetupCubit cubit) {
  cubit.savePersonalData(
    fullName: cubit.onboardingName.resolve(
      typedName: '',
      fallback: 'Fitness Day member',
    ),
    gender: 'female',
    birthDate: '1995-01-01T00:00:00.000Z',
    height: 165,
    weight: 60,
    activityLevelId: 'a',
    goalId: 'g',
    branchId: 'b',
  );
}

Future<void> _pumpUserInfo(WidgetTester tester, UserSetupCubit cubit) async {
  // The test font draws every glyph as a wide box and `tr()` echoes raw keys,
  // so the header title overflows here though it does not in the app. Only
  // that overflow is ignored; any other error still fails the test.
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exceptionAsString().contains('overflowed')) return;
    previous?.call(details);
  };
  addTearDown(() => FlutterError.onError = previous);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => BlocProvider.value(
        value: cubit,
        child: const MaterialApp(home: UserInfoPage()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('OnboardingName', () {
    test('phone sign-up asks for the name and submits what was typed', () {
      const name = OnboardingName.typedByUser();
      expect(name.asksUserForName, isTrue);
      expect(name.resolve(typedName: '  Sara Ali ', fallback: 'x'), 'Sara Ali');
    });

    test('Apple first sign-in uses the name Apple returned', () {
      final name = OnboardingName.fromIdentityProvider(' Jane Appleseed ');
      expect(name.asksUserForName, isFalse);
      expect(name.resolve(typedName: '', fallback: 'x'), 'Jane Appleseed');
    });

    test('Apple hidden / repeat sign-in (no name) never asks, uses fallback',
        () {
      for (final hidden in [null, '', '   ']) {
        final name = OnboardingName.fromIdentityProvider(hidden);
        expect(name.asksUserForName, isFalse);
        expect(
          name.resolve(typedName: '', fallback: 'Fitness Day member'),
          'Fitness Day member',
        );
      }
    });
  });

  group('UserSetupCubit', () {
    test('Apple name reaches complete-personal-data as fullName', () async {
      final repo = _FakeAuthRepo();
      final cubit = _cubit(repo);
      cubit.startIdentityProviderOnboarding(providerName: 'Jane Appleseed');
      _savePersonalData(cubit);
      await cubit.submitPersonalData();
      expect(repo.lastPersonalData?.fullName, 'Jane Appleseed');
      await cubit.close();
    });

    test('hidden Apple name still sends a non-empty fullName', () async {
      final repo = _FakeAuthRepo();
      final cubit = _cubit(repo);
      cubit.startIdentityProviderOnboarding(providerName: null);
      _savePersonalData(cubit);
      await cubit.submitPersonalData();
      expect(repo.lastPersonalData?.fullName, 'Fitness Day member');
      await cubit.close();
    });

    test('phone sign-in after an Apple attempt asks for the name again', () {
      final cubit = _cubit(_FakeAuthRepo());
      cubit.startIdentityProviderOnboarding(providerName: 'Jane');
      cubit.startPhoneOnboarding();
      expect(cubit.onboardingName.asksUserForName, isTrue);
      cubit.startIdentityProviderOnboarding(providerName: 'Jane');
      cubit.resetForNewSignup();
      expect(cubit.onboardingName.asksUserForName, isTrue);
    });
  });

  group('UserInfoPage', () {
    // Without EasyLocalization `tr()` echoes the key, which is stable to find.
    const nameHint = 'login.full_name_hint';
    const genderHint = 'login.gender_hint';

    testWidgets('after Sign in with Apple the name field is not shown',
        (tester) async {
      final cubit = _cubit(_FakeAuthRepo());
      cubit.startIdentityProviderOnboarding(providerName: null);
      await _pumpUserInfo(tester, cubit);
      expect(find.text(genderHint), findsOneWidget);
      expect(find.text(nameHint), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('after Google sign-in the name field is not shown',
        (tester) async {
      final cubit = _cubit(_FakeAuthRepo());
      cubit.startIdentityProviderOnboarding(providerName: 'Sam Google');
      await _pumpUserInfo(tester, cubit);
      expect(find.text(nameHint), findsNothing);
    });

    testWidgets('phone sign-up still asks for the name', (tester) async {
      final cubit = _cubit(_FakeAuthRepo());
      cubit.resetForNewSignup();
      await _pumpUserInfo(tester, cubit);
      expect(find.text(nameHint), findsOneWidget);
      expect(find.text(genderHint), findsOneWidget);
    });
  });
}
