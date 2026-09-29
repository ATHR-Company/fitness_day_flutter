import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:fitness_day/core/theme/app_colors.dart';
import 'package:fitness_day/core/theme/app_text_styles.dart';
import 'package:fitness_day/core/widgets/app_snack_bar.dart';

/// The device capabilities the app asks for before opening a picker.
enum MediaPermissionKind { camera, gallery, microphone, location }

class MediaPermissions {
  const MediaPermissions._();

  /// Ensures the requested permission is granted before proceeding.
  ///
  /// Returns true when granted, or limited (a partial photo grant).
  ///
  /// ### What the gallery grant does and does not control
  ///
  /// Android gallery needs no permission: `image_picker` runs on
  /// ACTION_PICK_IMAGES (see `configureMediaPickers`), which is out of process
  /// and hands back a per-item URI grant. The manifest declares no
  /// READ_MEDIA_* permission, as Google Play requires.
  ///
  /// On iOS the prompt is asked for before the picker opens, and a `limited`
  /// status is treated as success, not as a refusal.
  static Future<bool> ensure(
    BuildContext context,
    MediaPermissionKind kind,
  ) async {
    // Android picks through the system photo picker, which needs no grant, and
    // the manifest declares no media permission for Play policy reasons.
    if (kind == MediaPermissionKind.gallery &&
        defaultTargetPlatform == TargetPlatform.android) {
      return true;
    }

    final List<Permission> permissions = _permissionsFor(kind);
    final List<PermissionStatus> current = <PermissionStatus>[
      for (final Permission permission in permissions) await permission.status,
    ];

    if (current.any(_isUsable)) return true;

    // Nothing left to ask — the OS will not show the dialog again, so the only
    // way out is the app's settings page. Only the permission that maps to
    // something on this OS version can reach this state; the other one reports a
    // plain denial, never a permanent one.
    if (current.any((s) => s.isRestricted || s.isPermanentlyDenied)) {
      if (context.mounted) await _offerSettings(context, kind);
      return false;
    }

    final Map<Permission, PermissionStatus> updated =
        await permissions.request();

    if (updated.values.any(_isUsable)) return true;

    // A picker that just closes on refusal looks broken; say what was refused.
    if (context.mounted) {
      showAppSnackBar(context, text: _deniedMessage(kind), isError: true);
    }
    return false;
  }

  /// A partial photo grant is access, not a refusal — see the note on [ensure].
  static bool _isUsable(PermissionStatus status) =>
      status.isGranted || status.isLimited;

  /// The permissions to ask for, in the order they should be considered.
  ///
  /// Gallery only reaches here on iOS; Android returns early in [ensure].
  static List<Permission> _permissionsFor(MediaPermissionKind kind) {
    return switch (kind) {
      MediaPermissionKind.camera => const <Permission>[Permission.camera],
      MediaPermissionKind.microphone => const <Permission>[
        Permission.microphone,
      ],
      MediaPermissionKind.location => const <Permission>[
        Permission.locationWhenInUse,
      ],
      MediaPermissionKind.gallery => const <Permission>[Permission.photos],
    };
  }

  static String _deniedMessage(MediaPermissionKind kind) => switch (kind) {
        MediaPermissionKind.camera =>
          'image_picker.camera_permission_denied_message'.tr(),
        MediaPermissionKind.gallery =>
          'image_picker.photos_permission_denied_message'.tr(),
        MediaPermissionKind.microphone =>
          'image_picker.microphone_permission_message'.tr(),
        MediaPermissionKind.location =>
          'permissions_settings.permission_denied'.tr(),
      };

  static ({String title, String body}) _rationale(MediaPermissionKind kind) =>
      switch (kind) {
        MediaPermissionKind.camera => (
            title: 'image_picker.camera_permission_required'.tr(),
            body: 'image_picker.camera_permission_message'.tr(),
          ),
        MediaPermissionKind.gallery => (
            title: 'image_picker.photos_permission_required'.tr(),
            body: 'image_picker.photos_permission_message'.tr(),
          ),
        MediaPermissionKind.microphone => (
            title: 'image_picker.microphone_permission_required'.tr(),
            body: 'image_picker.microphone_permission_message'.tr(),
          ),
        MediaPermissionKind.location => (
            title: 'permissions_settings.permission_denied'.tr(),
            body: 'permissions_settings.permissions_info'.tr(),
          ),
      };

  static Future<void> _offerSettings(
    BuildContext context,
    MediaPermissionKind kind,
  ) async {
    final rationale = _rationale(kind);
    final bool? go = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        title: Text(rationale.title, style: TextStyleManager.heading3),
        content: Text(
          rationale.body,
          style: TextStyleManager.style11Medium
              .copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              'image_picker.cancel'.tr(),
              style: TextStyleManager.smallButtons
                  .copyWith(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'image_picker.open_settings'.tr(),
              style:
                  TextStyleManager.smallButtons.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );

    if (go ?? false) await openAppSettings();
  }
}
