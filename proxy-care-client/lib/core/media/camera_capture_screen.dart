import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/design_system.dart';
import '../l10n/generated/app_localizations.dart';
import 'photo_capture.dart';

/// The live camera, full screen: a preview with Take photo and Cancel,
/// then the still with Use photo and Retake. Pops with a
/// [PhotoCaptureResult]; there is no gallery or file picker path.
///
/// Prefers the front camera. The camera is released when the screen closes
/// or the app goes to the background, and opened again when it returns.
///
/// PII: the photo stays in memory (the camera plugin's own temporary file
/// aside) and is never logged.
class CameraCaptureScreen extends StatefulWidget {
  /// Creates the screen.
  const CameraCaptureScreen({super.key});

  @override
  State<CameraCaptureScreen> createState() => _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends State<CameraCaptureScreen> with WidgetsBindingObserver {
  /// High is 1280×720: medium is only 720×480. A 720p JPEG stays far below
  /// the server's 10 MB limit.
  static const _resolution = ResolutionPreset.high;

  /// The camera in use, once chosen.
  CameraDescription? _camera;

  /// The open camera; null while it is released.
  CameraController? _controller;

  /// The JPEG just taken, waiting for Use photo or Retake.
  Uint8List? _photo;

  bool _isTaking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _chooseAndOpenCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final camera = _camera;
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) {
      _releaseCamera();
    } else if (state == AppLifecycleState.resumed && camera != null && _controller == null) {
      _openCamera(camera);
    }
  }

  Future<void> _chooseAndOpenCamera() async {
    final List<CameraDescription> cameras;
    try {
      cameras = await availableCameras();
    } on CameraException catch (error) {
      _close(_resultOf(error));
      return;
    } on Exception {
      _close(const PhotoCaptureUnavailable());
      return;
    }
    if (!mounted) return;
    if (cameras.isEmpty) {
      _close(const PhotoCaptureUnavailable());
      return;
    }
    final camera = cameras.firstWhere((each) => each.lensDirection == CameraLensDirection.front, orElse: () => cameras.first);
    _camera = camera;
    await _openCamera(camera);
  }

  Future<void> _openCamera(CameraDescription camera) async {
    final controller = CameraController(camera, _resolution, enableAudio: false);
    setState(() => _controller = controller);
    try {
      await controller.initialize();
    } on CameraException catch (error) {
      // A camera released meanwhile (the app went to the background) fails
      // here too; only the camera still in use closes the screen.
      if (_controller == controller) _close(_resultOf(error));
      return;
    }
    if (mounted) setState(() {});
  }

  void _releaseCamera() {
    final controller = _controller;
    if (controller == null) return;
    setState(() => _controller = null);
    controller.dispose();
  }

  Future<void> _takePhoto() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _isTaking) return;
    setState(() => _isTaking = true);
    try {
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      if (mounted) setState(() => _photo = bytes);
    } on CameraException {
      // The shutter failed; the preview stays so the person can try again.
    } finally {
      if (mounted) setState(() => _isTaking = false);
    }
  }

  void _retake() => setState(() => _photo = null);

  void _usePhoto(Uint8List photo) => _close(PhotoCaptured(CapturedPhoto(bytes: photo, mimeType: 'image/jpeg')));

  void _close(PhotoCaptureResult result) {
    if (mounted) Navigator.of(context).pop(result);
  }

  /// A refused camera (browser prompt, system setting) is
  /// [PhotoCaptureDenied]; anything else means no usable camera.
  static PhotoCaptureResult _resultOf(CameraException error) => error.code.startsWith('CameraAccess') ? const PhotoCaptureDenied() : const PhotoCaptureUnavailable();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final photo = _photo;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Center(child: photo == null ? _preview() : Image.memory(photo, semanticLabel: l10n.a11yCaretakerPhotoTaken)),
            ),
            PcConstrainedContent(
              child: PcBottomActionArea(
                children: photo == null ? _shutterActions(l10n) : _reviewActions(l10n, photo),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _preview() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return const CircularProgressIndicator();
    return CameraPreview(controller);
  }

  List<Widget> _shutterActions(AppLocalizations l10n) {
    final isReady = _controller?.value.isInitialized ?? false;
    return [
      Semantics(
        identifier: 'cameraCapture.shutter',
        child: PcButton(
          label: l10n.caretakerPhotoTake,
          icon: const Icon(Icons.photo_camera_outlined),
          loading: _isTaking,
          onPressed: isReady && !_isTaking ? _takePhoto : null,
        ),
      ),
      Semantics(
        identifier: 'cameraCapture.cancel',
        child: PcButton(
          label: l10n.caretakerPhotoCancel,
          variant: PcButtonVariant.text,
          onPressed: () => _close(const PhotoCaptureCancelled()),
        ),
      ),
    ];
  }

  List<Widget> _reviewActions(AppLocalizations l10n, Uint8List photo) => [
    Semantics(
      identifier: 'cameraCapture.usePhoto',
      child: PcButton(label: l10n.caretakerPhotoUse, onPressed: () => _usePhoto(photo)),
    ),
    Semantics(
      identifier: 'cameraCapture.retake',
      child: PcButton(label: l10n.caretakerPhotoRetake, variant: PcButtonVariant.text, onPressed: _retake),
    ),
  ];
}
