import 'package:flutter/material.dart';
import '../../../widgets/edit_columns_dialog.dart';

/// AddFilterDialog is a thin wrapper around EditColumnsDialog that prepares
/// the list of columns and returns the selected columns when Apply is pressed.
class AddFilterDialog extends StatelessWidget {
  final List<String> allColumns;
  final List<String> currentSelected;
  final String title;

  const AddFilterDialog({
    super.key,
    required this.allColumns,
    required this.currentSelected,
    this.title = 'Add Filters',
  });

  @override
  Widget build(BuildContext context) {
    return EditColumnsDialog(
      allColumns: allColumns,
      selectedColumns: currentSelected,
      title: title,
      // When used for adding filters we should not save the chosen columns
      // as the user's preferred columns - they are temporary selections.
      saveOnApply: false,
      // When the user hits Apply inside the EditColumnsDialog, pop the
      // dialog with the selected list. This keeps the AddFilterDialog
      // behavior distinct from other uses of EditColumnsDialog.
      onApply: (sel) => Navigator.of(context).pop(sel),
    );
  }
}
