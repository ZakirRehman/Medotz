import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medots/core/backup/local_backup_service.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/database/database_provider.dart';
import 'package:medots/core/database/dose_inventory_extension.dart';
import 'package:medots/core/notifications/notification_service.dart';
import 'package:medots/core/theme/app_colors.dart';
import 'package:medots/core/theme/white_glass_card.dart';

/// Pure-White frosted-glass bottom sheet for offline JSON backup and restore.
class BackupRestoreSheet extends ConsumerStatefulWidget {
  const BackupRestoreSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const BackupRestoreSheet(),
    );
  }

  @override
  ConsumerState<BackupRestoreSheet> createState() => _BackupRestoreSheetState();
}

class _BackupRestoreSheetState extends ConsumerState<BackupRestoreSheet> {
  List<BackupFileInfo> _backups = const <BackupFileInfo>[];
  bool _isLoading = true;
  bool _isBusy = false;
  String? _statusMessage;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    _loadBackups();
  }

  Future<void> _loadBackups() async {
    final List<BackupFileInfo> files =
        await ref.read(localBackupServiceProvider).listSavedBackups();
    if (!mounted) return;
    setState(() {
      _backups = files;
      _isLoading = false;
    });
  }

  Future<void> _exportSnapshot() async {
    setState(() {
      _isBusy = true;
      _statusMessage = null;
    });

    try {
      final BackupFileInfo info =
          await ref.read(localBackupServiceProvider).exportSnapshot();
      final String json = await info.file.readAsString();
      await Clipboard.setData(ClipboardData(text: json));
      HapticFeedback.mediumImpact();

      await _loadBackups();
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _statusIsError = false;
        _statusMessage =
            'Saved ${info.fileName} and copied JSON to clipboard.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _statusIsError = true;
        _statusMessage = 'Export failed: $error';
      });
    }
  }

  Future<bool> _confirmReplaceDialog() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.pureWhite,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.hairlineBorder),
          ),
          title: const Text(
            'Replace Current Schedules?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.inkPrimary,
            ),
          ),
          content: const Text(
            'Restoring a backup replaces all current parent profiles, tablets, stock counts, and daily reminder schedules.',
            style: TextStyle(fontSize: 14, color: AppColors.inkSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.inkSecondary),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.electricViolet,
                foregroundColor: AppColors.pureWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Restore'),
            ),
          ],
        );
      },
    );
    return confirmed == true;
  }

  Future<void> _restoreFromRawJson(String rawJson) async {
    final bool confirmed = await _confirmReplaceDialog();
    if (!confirmed || !mounted) return;

    setState(() {
      _isBusy = true;
      _statusMessage = null;
    });

    try {
      final AppDatabase db = ref.read(databaseProvider);
      final List<DoseSchedule> staleSchedules =
          await db.select(db.doseSchedules).get();
      final List<Tablet> staleTablets = await db.select(db.tablets).get();

      await ref.read(localBackupServiceProvider).restoreFromJsonString(rawJson);

      for (final DoseSchedule schedule in staleSchedules) {
        await NotificationService.instance.cancelSchedule(schedule.id);
      }
      for (final Tablet tablet in staleTablets) {
        await NotificationService.instance.cancelRefillAlert(tablet.id);
      }
      await db.syncAllActiveAlarms(NotificationService.instance);

      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _statusIsError = false;
        _statusMessage = 'Backup restored & reminders rescheduled';
      });
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _statusIsError = true;
        _statusMessage = 'Invalid backup JSON: ${error.message}';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _statusIsError = true;
        _statusMessage = 'Restore failed: $error';
      });
    }
  }

  Future<void> _openPasteJsonDialog() async {
    final TextEditingController controller = TextEditingController();
    final String? pastedJson = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.pureWhite,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.hairlineBorder),
          ),
          title: const Text(
            'Paste JSON Backup',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.inkPrimary,
            ),
          ),
          content: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () async {
                      final ClipboardData? clip =
                          await Clipboard.getData(Clipboard.kTextPlain);
                      if (clip?.text != null) {
                        controller.text = clip!.text!;
                      }
                    },
                    icon: const Icon(
                      CupertinoIcons.doc_on_clipboard,
                      size: 16,
                      color: AppColors.electricViolet,
                    ),
                    label: const Text(
                      'Paste from Clipboard',
                      style: TextStyle(
                        color: AppColors.electricViolet,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                TextField(
                  controller: controller,
                  maxLines: 6,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.inkPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: '{ "parents": [...], "tablets": [...] }',
                    hintStyle: const TextStyle(
                      color: AppColors.inkMuted,
                      fontSize: 12,
                    ),
                    filled: true,
                    fillColor: AppColors.porcelainSurface,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.hairlineBorder,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.electricViolet,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.inkSecondary),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.electricViolet,
                foregroundColor: AppColors.pureWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (pastedJson != null && pastedJson.isNotEmpty) {
      await _restoreFromRawJson(pastedJson);
    }
  }

  String _formatDate(DateTime dt) {
    final DateTime local = dt.toLocal();
    final String y = local.year.toString().padLeft(4, '0');
    final String m = local.month.toString().padLeft(2, '0');
    final String d = local.day.toString().padLeft(2, '0');
    final String hh = local.hour.toString().padLeft(2, '0');
    final String mm = local.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  @override
  Widget build(BuildContext context) {
    return PureWhiteSheetContainer(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.82,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Offline Backup & Restore',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                  letterSpacing: -0.3,
                  color: AppColors.inkPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Local JSON snapshots — no cloud account needed',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.inkSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.porcelainSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.hairlineBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.electricViolet,
                          foregroundColor: AppColors.pureWhite,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _isBusy ? null : _exportSnapshot,
                        icon: const Icon(
                          CupertinoIcons.arrow_down_doc,
                          size: 18,
                        ),
                        label: const Text(
                          'Export Backup Snapshot',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 44,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.pureWhite,
                          foregroundColor: AppColors.inkPrimary,
                          side: const BorderSide(
                            color: AppColors.hairlineBorder,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _isBusy ? null : _openPasteJsonDialog,
                        icon: const Icon(
                          CupertinoIcons.doc_on_clipboard,
                          size: 16,
                          color: AppColors.electricViolet,
                        ),
                        label: const Text(
                          'Paste JSON Backup',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_statusMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: _statusIsError
                        ? AppColors.crimsonTint
                        : AppColors.violetTint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _statusIsError
                          ? AppColors.studioCrimson
                          : AppColors.violetBorder,
                    ),
                  ),
                  child: Text(
                    _statusMessage!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _statusIsError
                          ? AppColors.studioCrimson
                          : AppColors.electricViolet,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              const Text(
                'Saved Snapshots',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkPrimary,
                ),
              ),
              const SizedBox(height: 8),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.electricViolet,
                    ),
                  ),
                )
              else if (_backups.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.porcelainSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.hairlineBorder),
                  ),
                  child: const Text(
                    'No local snapshots yet. Tap Export Backup Snapshot above.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.inkSecondary,
                    ),
                  ),
                )
              else
                for (final BackupFileInfo info in _backups)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.porcelainSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.hairlineBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                info.fileName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.inkPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_formatDate(info.modifiedAt)} • ${_formatSize(info.byteSize)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.inkSecondary,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _isBusy
                              ? null
                              : () async {
                                  final String raw =
                                      await info.file.readAsString();
                                  await _restoreFromRawJson(raw);
                                },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.violetTint,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.violetBorder),
                            ),
                            child: const Text(
                              'Restore',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.electricViolet,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            CupertinoIcons.trash,
                            size: 18,
                            color: AppColors.studioCrimson,
                          ),
                          onPressed: _isBusy
                              ? null
                              : () async {
                                  if (await info.file.exists()) {
                                    await info.file.delete();
                                  }
                                  await _loadBackups();
                                },
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
