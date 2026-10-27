import 'package:easy_localization/easy_localization.dart';
import 'package:fitness_day/core/constant/app_assets.dart';
import 'package:fitness_day/core/constant/app_locale.dart';
import 'package:fitness_day/core/routes/shared/shared_routes.dart';
import 'package:fitness_day/core/theme/app_colors.dart';
import 'package:fitness_day/core/theme/app_text_styles.dart';
import 'package:fitness_day/core/widgets/app_image.dart';
import 'package:fitness_day/core/widgets/custom_button.dart';
import 'package:fitness_day/generated/locale_keys.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// First step of onboarding: the app language.
///
/// A choice is applied the moment it is tapped, so this screen — and the
/// onboarding slides after it — re-render in that language and direction
/// (RTL/LTR) before the user reads any further. easy_localization persists it,
/// and [AppLocale] keeps the `lang` header of the sign-in request in step.
class LanguageSelectionPage extends StatefulWidget {
  const LanguageSelectionPage({super.key});

  @override
  State<LanguageSelectionPage> createState() => _LanguageSelectionPageState();
}

class _LanguageSelectionPageState extends State<LanguageSelectionPage> {
  String? _selectedLang;

  /// True while a locale switch is loading. Taps are ignored meanwhile so two
  /// overlapping switches cannot leave one language's translations loaded
  /// under the other's locale.
  bool _applying = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Preselect whatever the app is already showing.
    _selectedLang ??= context.locale.languageCode;
  }

  Future<void> _applyLanguage(String langCode) async {
    _applying = true;
    try {
      AppLocale.set(langCode);
      if (context.locale.languageCode != langCode) {
        await context.setLocale(Locale(langCode));
      }
    } finally {
      _applying = false;
    }
  }

  Future<void> _onLanguageTap(String langCode) async {
    if (_applying || langCode == _selectedLang) return;
    setState(() => _selectedLang = langCode);
    await _applyLanguage(langCode);
  }

  Future<void> _onContinue() async {
    if (_applying) return;
    await _applyLanguage(_selectedLang ?? context.locale.languageCode);
    if (!mounted) return;
    // Pushed, not replaced: back from the first slide returns here so the
    // language can still be changed before onboarding is finished.
    context.push(SharedRoutes.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    // `.tr()` does not subscribe to locale changes; reading the locale does,
    // so the texts below switch language as soon as an option is tapped.
    context.locale;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.splashBackgroundGradient,
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        SizedBox(height: 56.h),

                        AppImage(SvgIcons.logo, height: 130.h),

                        SizedBox(height: 40.h),

                        Text(
                          LocaleKeys.onboarding_language_title.tr(),
                          textAlign: TextAlign.center,
                          style: TextStyleManager.heading1.copyWith(
                            color: AppColors.black,
                          ),
                        ),

                        SizedBox(height: 8.h),

                        Text(
                          LocaleKeys.onboarding_language_subtitle.tr(),
                          textAlign: TextAlign.center,
                          style: TextStyleManager.style13Medium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),

                        SizedBox(height: 32.h),

                        _LanguageOption(
                          title: LocaleKeys.profile_arabic.tr(),
                          svgPath: SvgIcons.arabic,
                          isSelected: _selectedLang == 'ar',
                          onTap: () => _onLanguageTap('ar'),
                        ),

                        SizedBox(height: 16.h),

                        _LanguageOption(
                          title: LocaleKeys.profile_english.tr(),
                          svgPath: SvgIcons.english,
                          isSelected: _selectedLang == 'en',
                          onTap: () => _onLanguageTap('en'),
                        ),

                        const Spacer(),

                        SizedBox(height: 32.h),

                        CustomButton(
                          text: LocaleKeys.onboarding_continue.tr(),
                          onPressed: _onContinue,
                        ),

                        SizedBox(height: 32.h),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// One selectable language row: flag, native name, radio-style indicator.
class _LanguageOption extends StatelessWidget {
  final String title;
  final String svgPath;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.title,
    required this.svgPath,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(16.r);

    return Semantics(
      selected: isSelected,
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Ink(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.lightGreenBackground2
                  : AppColors.white,
              borderRadius: borderRadius,
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.borderGrey,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                AppImage(svgPath, width: 36.w, height: 36.w),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyleManager.style14Bold.copyWith(
                      color: AppColors.black,
                    ),
                  ),
                ),
                Icon(
                  isSelected ? Icons.check_circle : Icons.circle_outlined,
                  color: isSelected ? AppColors.primary : AppColors.divider,
                  size: 22.sp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
