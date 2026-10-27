import 'package:easy_localization/easy_localization.dart';
import 'package:fitness_day/core/theme/app_colors.dart';
import 'package:fitness_day/core/theme/app_text_styles.dart';
import 'package:fitness_day/generated/locale_keys.g.dart';
import 'package:flutter/material.dart';

/// "By continuing you agree to the Terms of Service and Privacy Policy" line
/// shown at the foot of the login screen — the first screen every account
/// passes through.
class AuthAgreementText extends StatelessWidget {
  const AuthAgreementText({super.key});

  @override
  Widget build(BuildContext context) {
    final linkStyle = TextStyleManager.style11Medium.copyWith(
      color: AppColors.primary,
    );

    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: TextStyleManager.style11Medium.copyWith(color: AppColors.black),
        children: [
          TextSpan(text: LocaleKeys.login_agreement_text.tr()),
          TextSpan(
            text: LocaleKeys.login_terms_of_service.tr(),
            style: linkStyle,
          ),
          TextSpan(text: LocaleKeys.login_and.tr()),
          TextSpan(
            text: LocaleKeys.login_privacy_policy.tr(),
            style: linkStyle,
          ),
          TextSpan(text: LocaleKeys.login_in_fitness_day.tr()),
        ],
      ),
    );
  }
}
