import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medots/core/database/app_database.dart';
import 'package:medots/core/database/database_provider.dart';
import 'package:medots/core/database/dose_inventory_extension.dart';
import 'package:medots/core/theme/app_colors.dart';
import 'package:medots/core/theme/white_glass_card.dart';
import 'package:medots/features/deck/parent_deck_screen.dart';

/// Pure-White frosted-glass sheet to add, rename, reorder, or delete parents.
class ParentProfileSheet extends ConsumerStatefulWidget {
  const ParentProfileSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ParentProfileSheet(),
    );
  }

  @override
  ConsumerState<ParentProfileSheet> createState() => _ParentProfileSheetState();
}

class _ParentProfileSheetState extends ConsumerState<ParentProfileSheet> {
  final TextEditingController _newNameController = TextEditingController();
  final TextEditingController _newRelationController = TextEditingController();
  final TextEditingController _editNameController = TextEditingController();
  final TextEditingController _editRelationController = TextEditingController();
  int? _editingParentId;

  @override
  void dispose() {
    _newNameController.dispose();
    _newRelationController.dispose();
    _editNameController.dispose();
    _editRelationController.dispose();
    super.dispose();
  }

  void _startInlineEdit(Parent parent) {
    setState(() {
      _editingParentId = parent.id;
      _editNameController.text = parent.name;
      _editRelationController.text = parent.relationLabel;
    });
  }

  Future<void> _saveInlineEdit(int parentId) async {
    final String name = _editNameController.text.trim();
    if (name.isEmpty) return;

    HapticFeedback.mediumImpact();
    await ref.read(databaseProvider).upsertParent(
          id: parentId,
          name: name,
          relationLabel: _editRelationController.text.trim(),
        );
    if (mounted) {
      setState(() => _editingParentId = null);
    }
  }

  Future<void> _addParent() async {
    final String name = _newNameController.text.trim();
    if (name.isEmpty) return;

    HapticFeedback.mediumImpact();
    await ref.read(databaseProvider).upsertParent(
          name: name,
          relationLabel: _newRelationController.text.trim().isEmpty
              ? 'Parent'
              : _newRelationController.text.trim(),
        );
    _newNameController.clear();
    _newRelationController.clear();
  }

  Future<void> _moveParent(
    List<Parent> parents,
    int index,
    int direction,
  ) async {
    final int targetIndex = index + direction;
    if (targetIndex < 0 || targetIndex >= parents.length) return;

    HapticFeedback.selectionClick();
    final List<int> ids = parents.map((p) => p.id).toList();
    final int moved = ids.removeAt(index);
    ids.insert(targetIndex, moved);
    await ref.read(databaseProvider).reorderParents(ids);
  }

  @override
  Widget build(BuildContext context) {
    final parentsAsync = ref.watch(parentsStreamProvider);

    return PureWhiteSheetContainer(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Parent Profiles',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.25,
                letterSpacing: -0.3,
                color: AppColors.inkPrimary,
              ),
            ),
            const SizedBox(height: 12),
            parentsAsync.when(
              data: (parents) {
                final bool canDelete = parents.length > 1;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < parents.length; i++)
                      _buildParentRow(parents, i, canDelete),
                  ],
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.electricViolet,
                  ),
                ),
              ),
              error: (error, _) => Text(
                'Unable to load profiles: $error',
                style: const TextStyle(color: AppColors.studioCrimson),
              ),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: AppColors.subtleDivider),
            const SizedBox(height: 14),
            const Text(
              'Add Profile',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.inkPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newNameController,
                    textCapitalization: TextCapitalization.words,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.inkPrimary,
                    ),
                    decoration: _inputDecoration('Name (e.g., Grandma)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _newRelationController,
                    textCapitalization: TextCapitalization.words,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.inkPrimary,
                    ),
                    decoration: _inputDecoration('Relation (e.g., Mother)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 46,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.electricViolet,
                  foregroundColor: AppColors.pureWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _addParent,
                child: const Text(
                  'Add Parent',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParentRow(List<Parent> parents, int index, bool canDelete) {
    final Parent parent = parents[index];
    final bool isEditing = _editingParentId == parent.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.porcelainSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.hairlineBorder, width: 1.0),
      ),
      child: isEditing
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _editNameController,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.inkPrimary,
                        ),
                        decoration: _inputDecoration('Name'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _editRelationController,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.inkPrimary,
                        ),
                        decoration: _inputDecoration('Relation'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => setState(() => _editingParentId = null),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: AppColors.inkSecondary),
                      ),
                    ),
                    const SizedBox(width: 6),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.electricViolet,
                        foregroundColor: AppColors.pureWhite,
                      ),
                      onPressed: () => _saveInlineEdit(parent.id),
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        parent.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkPrimary,
                        ),
                      ),
                      Text(
                        parent.relationLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(CupertinoIcons.chevron_up, size: 18),
                  color: index > 0 ? AppColors.inkPrimary : AppColors.inkMuted,
                  onPressed:
                      index > 0 ? () => _moveParent(parents, index, -1) : null,
                ),
                IconButton(
                  icon: const Icon(CupertinoIcons.chevron_down, size: 18),
                  color: index < parents.length - 1
                      ? AppColors.inkPrimary
                      : AppColors.inkMuted,
                  onPressed: index < parents.length - 1
                      ? () => _moveParent(parents, index, 1)
                      : null,
                ),
                IconButton(
                  icon: const Icon(CupertinoIcons.pencil, size: 18),
                  color: AppColors.electricViolet,
                  onPressed: () => _startInlineEdit(parent),
                ),
                IconButton(
                  icon: const Icon(CupertinoIcons.trash, size: 18),
                  color: canDelete
                      ? AppColors.studioCrimson
                      : AppColors.inkMuted,
                  onPressed: canDelete
                      ? () {
                          HapticFeedback.mediumImpact();
                          ref.read(databaseProvider).deleteParent(parent.id);
                        }
                      : null,
                ),
              ],
            ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.inkMuted, fontSize: 13),
      filled: true,
      fillColor: AppColors.pureWhite,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.hairlineBorder,
          width: 1.0,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.electricViolet,
          width: 1.4,
        ),
      ),
    );
  }
}
