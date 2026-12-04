import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../formatting/india_display_formatters.dart';
import '../media/camera_photo_capture.dart';
import '../media/photo_capture.dart';
import '../permissions/camera_permission.dart';
import '../permissions/system_camera_permission.dart';
import '../platform/app_platform.dart';
import '../platform/external_link_launcher.dart';
import '../utils/clock.dart';
import 'router_providers.dart';

/// The platform of this build.
final appPlatformProvider = Provider<AppPlatform>((ref) => AppPlatform.current);

/// Date, number and amount formatting (requires
/// `IndiaDisplayFormatters.initialize`, done in bootstrap).
final displayFormattersProvider = Provider<IndiaDisplayFormatters>(
  (ref) => IndiaDisplayFormatters(),
);

/// The current time. Tests override it with a controllable clock.
final clockProvider = Provider<Clock>((ref) => DateTime.now);

/// Opens public web pages such as the Terms of Service.
final externalLinkLauncherProvider = Provider<ExternalLinkLauncher>(
  (ref) => const PendingExternalLinkLauncher(),
);

/// Takes photos with the live device camera (camera only, never the
/// gallery), full screen on the root navigator.
final photoCaptureProvider = Provider<PhotoCapture>(
  (ref) => CameraPhotoCapture(ref.watch(rootNavigatorKeyProvider)),
);

/// Asks for camera permission and opens the app's system settings: the
/// operating system's on Android and iOS; in a browser the camera shows
/// the browser's own prompt.
final cameraPermissionProvider = Provider<CameraPermission>(
  (ref) => switch (ref.watch(appPlatformProvider)) {
    AppPlatform.android || AppPlatform.ios => const SystemCameraPermission(),
    AppPlatform.web || AppPlatform.other => const CameraPromptsPermission(),
  },
);
