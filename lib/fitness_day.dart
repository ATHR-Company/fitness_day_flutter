import 'package:easy_localization/easy_localization.dart';
import 'package:fitness_day/core/routes/app_router.dart';
import 'package:fitness_day/core/theme/app_text_styles.dart';
import 'package:fitness_day/core/injection/injection_container.dart' as di;
import 'package:fitness_day/features/specialist/auth/presentation/manager/auth_cubit.dart';
import 'package:fitness_day/features/user/auth/presentation/manager/user_auth_cubit.dart';
import 'package:fitness_day/features/user/auth/presentation/manager/user_setup_cubit.dart';
import 'package:fitness_day/features/user/profile/presentation/manager/user_profile_cubit.dart';
import 'package:fitness_day/core/widgets/offline_banner.dart';
import 'package:fitness_day/features/user/challenges/presentation/widgets/achievement_unlocked_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The active role for the current session.
enum AppRole { none, user, specialist }

/// Global notifier for the session's role. Set by the login flow
/// ([UserAuthCubit]) once the server reports the account's role, by
/// SplashScreen on a restored session, and reset to [AppRole.none] on logout.
/// Consumed by LogoutDialog, notification routing and the language dialog.
class RoleNotifier extends ValueNotifier<AppRole> {
  RoleNotifier() : super(AppRole.none);

  static final instance = RoleNotifier();

  void setRole(AppRole role) => value = role;
}

class FitnessDay extends StatelessWidget {
  const FitnessDay({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => di.getIt<AuthCubit>(),
            ),
            BlocProvider(
              create: (context) => di.getIt<UserAuthCubit>(),
            ),
            BlocProvider(
              // Not lazy: lookups (goals, etc.) must start fetching at app
              // startup for every user, not just those going through
              // onboarding — otherwise a returning user who jumps straight
              // to Profile sees a blank goal until lookups happen to load.
              lazy: false,
              create: (context) => di.getIt<UserSetupCubit>()..fetchLookups(),
            ),
            BlocProvider(
              create: (context) => di.getIt<UserProfileCubit>(),
            ),
          ],
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark,
              statusBarBrightness: Brightness.light,
              systemNavigationBarColor: Colors.white,
              systemNavigationBarIconBrightness: Brightness.dark,
            ),
            child: MaterialApp.router(
              title: 'Fitness Day',
              debugShowCheckedModeBanner: false,
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
                fontFamily: TextStyleManager.fontFamily,
                appBarTheme: const AppBarTheme(
                  systemOverlayStyle: SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    statusBarIconBrightness: Brightness.dark,
                    statusBarBrightness: Brightness.light,
                  ),
                ),
              ),
              // Single stable router — never swapped, so navigation state is preserved.
              routerConfig: AppRouter.router,
              // App-wide offline banner: slides down whenever the device
              // loses connectivity, on top of every route.
              //
              // The achievement overlay sits inside it, so a badge unlocked
              // just as the connection drops never covers the banner. Both are
              // here rather than on a screen because the events that drive them
              // arrive regardless of where the user is.
              builder: (context, child) {
                final mq = MediaQuery.of(context);

                return MediaQuery(
                  // Ceiling on the device's font-size setting.
                  //
                  // Sizes here come from ScreenUtil (`.sp`), which scales to
                  // the screen; the OS text scale then multiplies on top of
                  // that. Past ~1.3 the compounded result overflows fixed-height
                  // rows, buttons and dialogs across the app — so the setting is
                  // honoured up to a bound the layouts can actually absorb,
                  // rather than ignored outright.
                  data: mq.copyWith(
                    textScaler: mq.textScaler.clamp(
                      minScaleFactor: 1.0,
                      maxScaleFactor: 1.3,
                    ),
                  ),
                  child: OfflineBanner(
                    child: AchievementUnlockedOverlay(
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
