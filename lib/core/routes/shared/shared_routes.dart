/// Routes shared between User and Specialist flows.
/// Both [UserAppRoutes] and [SpecialistAppRoutes] must keep these paths identical.
class SharedRoutes {
  static const String splash = '/';

  /// First-launch language picker; leads into [onboarding].
  static const String languageSelection = '/language';
  static const String onboarding = '/onboarding';
}
