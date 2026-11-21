import 'package:material_ui/material_ui.dart';

Future<bool> programAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
    return true;
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage(error))));
    }
    return false;
  }
}

String errorMessage(Object error) => switch (error) {
  ArgumentError e => '${e.message}',
  StateError e => e.message,
  _ => 'Could not save changes. Please try again.',
};

Future<bool> confirmDelete(
  BuildContext context,
  String title,
  String message,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ??
    false;

List<int> moveItem(List<int> ids, int from, int to) {
  final result = [...ids];

  result.insert(to, result.removeAt(from));
  return result;
}
