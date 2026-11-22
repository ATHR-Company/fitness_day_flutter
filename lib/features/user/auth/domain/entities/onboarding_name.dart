/// Where the name sent with the personal-data step comes from.
///
/// App Review guideline 4 (Sign in with Apple): an account created through
/// Apple — or Google — already carries the person's name from the identity
/// provider, so onboarding must not ask for it again. Apple only hands the
/// name out on the very first authorization and the user may hide it; even
/// then the app must not ask, so a neutral placeholder is sent instead (the
/// API rejects an empty `fullName`) and the user can change it later from
/// Profile → Edit profile.
class OnboardingName {
  final bool fromIdentityProvider;
  final String? providerName;

  const OnboardingName.typedByUser()
      : fromIdentityProvider = false,
        providerName = null;

  OnboardingName.fromIdentityProvider(String? name)
      : fromIdentityProvider = true,
        providerName = _clean(name);

  bool get asksUserForName => !fromIdentityProvider;

  /// The value to submit as `fullName`.
  String resolve({required String typedName, required String fallback}) {
    if (!fromIdentityProvider) return typedName.trim();
    return providerName ?? fallback;
  }

  static String? _clean(String? name) {
    final trimmed = name?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
