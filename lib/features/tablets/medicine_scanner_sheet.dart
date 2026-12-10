import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medots/core/medicine/medicine_info_service.dart';
import 'package:medots/core/theme/app_colors.dart';
import 'package:medots/core/theme/white_glass_card.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Result returned from [MedicineScannerSheet] containing raw code & lookup data.
class MedicineScanResult {
  const MedicineScanResult({
    required this.rawCode,
    this.info,
  });

  final String rawCode;
  final MedicineInfoResult? info;
}

/// Pure-White frosted-glass camera scanner sheet for medicine barcodes & QR codes.
class MedicineScannerSheet extends ConsumerStatefulWidget {
  const MedicineScannerSheet({super.key});

  static Future<MedicineScanResult?> show(BuildContext context) {
    return showModalBottomSheet<MedicineScanResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const MedicineScannerSheet(),
    );
  }

  @override
  ConsumerState<MedicineScannerSheet> createState() =>
      _MedicineScannerSheetState();
}

class _MedicineScannerSheetState extends ConsumerState<MedicineScannerSheet> {
  late final MobileScannerController _controller;
  bool _isHandlingDetection = false;
  bool _isLookingUp = false;
  bool _didPop = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
  }

  @override
  void dispose() {
    try {
      unawaited(_controller.dispose().catchError((Object _) {}));
    } catch (_) {
      // Ignore controller disposal errors on teardown.
    }
    super.dispose();
  }

  Future<void> _stopScannerSafely() async {
    try {
      await _controller.stop();
    } catch (_) {
      // Ignore stop errors if camera was never started or already stopped.
    }
  }

  void _popOnce(MedicineScanResult result) {
    if (!mounted || _didPop) return;
    _didPop = true;
    Navigator.of(context).pop(result);
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isHandlingDetection || _didPop) return;

    String? rawValue;
    for (final Barcode barcode in capture.barcodes) {
      final String? candidate = barcode.rawValue?.trim();
      if (candidate != null && candidate.isNotEmpty) {
        rawValue = candidate;
        break;
      }
    }
    if (rawValue == null) return;

    _isHandlingDetection = true;
    HapticFeedback.mediumImpact();
    await _stopScannerSafely();

    // 1. Try direct structured QR JSON payload first.
    final MedicineInfoResult? qrResult =
        MedicineInfoService.tryParseQrJson(rawValue);
    if (qrResult != null) {
      _popOnce(MedicineScanResult(rawCode: rawValue, info: qrResult));
      return;
    }

    if (mounted) {
      setState(() => _isLookingUp = true);
    }

    // 2. Otherwise resolve numeric barcode/NDC or plain-text medicine name.
    final MedicineInfoService service = ref.read(medicineInfoServiceProvider);
    final bool isBarcode = _looksLikeBarcode(rawValue);
    final MedicineInfoResult? resolved = isBarcode
        ? await service.fetchByBarcode(rawValue)
        : await service.fetchByName(rawValue);

    _popOnce(MedicineScanResult(rawCode: rawValue, info: resolved));
  }

  static bool _looksLikeBarcode(String value) {
    final String trimmed = value.trim();
    if (!RegExp(r'^[\d-]+$').hasMatch(trimmed)) {
      return false;
    }
    final String digits = trimmed.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 8;
  }

  Future<void> _toggleTorch() async {
    HapticFeedback.selectionClick();
    try {
      await _controller.toggleTorch();
    } catch (_) {
      // Torch may be unavailable on simulators or cameras without flash.
    }
  }

  @override
  Widget build(BuildContext context) {
    return PureWhiteSheetContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Scan Medicine Box or QR',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    letterSpacing: -0.3,
                    color: AppColors.inkPrimary,
                  ),
                ),
              ),
              ValueListenableBuilder<MobileScannerState>(
                valueListenable: _controller,
                builder: (context, state, _) {
                  final bool isTorchOn = state.torchState == TorchState.on;
                  return Semantics(
                    button: true,
                    toggled: isTorchOn,
                    label: isTorchOn ? 'Turn off torch' : 'Turn on torch',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _toggleTorch,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isTorchOn
                              ? AppColors.violetTint
                              : AppColors.porcelainSurface,
                          border: Border.all(
                            color: isTorchOn
                                ? AppColors.electricViolet
                                : AppColors.hairlineBorder,
                            width: 1.0,
                          ),
                        ),
                        child: Icon(
                          CupertinoIcons.bolt_fill,
                          size: 16,
                          color: isTorchOn
                              ? AppColors.electricViolet
                              : AppColors.inkSecondary,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Close scanner',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.porcelainSurface,
                      border: Border.all(
                        color: AppColors.hairlineBorder,
                        width: 1.0,
                      ),
                    ),
                    child: const Icon(
                      CupertinoIcons.xmark,
                      size: 16,
                      color: AppColors.inkSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 260,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MobileScanner(
                    controller: _controller,
                    onDetect: _onDetect,
                    placeholderBuilder: (context) => Container(
                      color: AppColors.porcelainSurface,
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(
                        color: AppColors.electricViolet,
                      ),
                    ),
                    errorBuilder: (context, error) {
                      final bool denied = error.errorCode ==
                          MobileScannerErrorCode.permissionDenied;
                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.porcelainSurface,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: AppColors.hairlineBorder,
                            width: 1.0,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.violetTint,
                                border: Border.all(
                                  color: AppColors.violetBorder,
                                  width: 1.0,
                                ),
                              ),
                              child: const Icon(
                                CupertinoIcons.camera,
                                size: 20,
                                color: AppColors.electricViolet,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              denied
                                  ? 'Camera Permission Required'
                                  : 'Camera Unavailable',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.inkPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              denied
                                  ? 'Open Settings -> Medotz and enable Camera access to scan medicine barcodes and QR codes.'
                                  : 'Unable to start the camera on this device. You can still type tablet details manually.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.35,
                                color: AppColors.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  IgnorePointer(
                    child: Center(
                      child: Container(
                        width: 210,
                        height: 140,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.electricViolet,
                            width: 2.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_isLookingUp)
                    Container(
                      color: AppColors.pureWhite.withValues(alpha: 0.94),
                      alignment: Alignment.center,
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(
                            color: AppColors.electricViolet,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Looking up medicine...',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Align the strip barcode or prescription QR inside the frame',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.inkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
