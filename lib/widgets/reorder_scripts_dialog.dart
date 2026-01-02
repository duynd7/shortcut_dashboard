import 'package:flutter/material.dart';
import '../models/script_item.dart';

class ReorderScriptsDialog extends StatefulWidget {
  final List<ScriptItem> scripts;

  const ReorderScriptsDialog({super.key, required this.scripts});

  @override
  State<ReorderScriptsDialog> createState() => _ReorderScriptsDialogState();
}

class _ReorderScriptsDialogState extends State<ReorderScriptsDialog> {
  late List<ScriptItem> _scripts;

  @override
  void initState() {
    super.initState();
    _scripts = List.from(widget.scripts);
  }

  void _moveUp(int index) {
    if (index > 0) {
      setState(() {
        final item = _scripts.removeAt(index);
        _scripts.insert(index - 1, item);
      });
    }
  }

  void _moveDown(int index) {
    if (index < _scripts.length - 1) {
      setState(() {
        final item = _scripts.removeAt(index);
        _scripts.insert(index + 1, item);
      });
    }
  }

  void _moveToTop(int index) {
    if (index > 0) {
      setState(() {
        final item = _scripts.removeAt(index);
        _scripts.insert(0, item);
      });
    }
  }

  void _moveToBottom(int index) {
    if (index < _scripts.length - 1) {
      setState(() {
        final item = _scripts.removeAt(index);
        _scripts.add(item);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 500,
        height: 600,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.sort, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Reorder Scripts',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Drag items to reorder or use the arrow buttons',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ReorderableListView.builder(
                itemCount: _scripts.length,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) {
                      newIndex -= 1;
                    }
                    final item = _scripts.removeAt(oldIndex);
                    _scripts.insert(newIndex, item);
                  });
                },
                itemBuilder: (context, index) {
                  final script = _scripts[index];
                  return Card(
                    key: ValueKey(script.id),
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.drag_handle, color: Colors.grey),
                          const SizedBox(width: 8),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: script.color,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              script.icon,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      title: Text(script.name),
                      subtitle: Text(
                        script.scriptType.name.toUpperCase(),
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.vertical_align_top,
                              size: 20,
                            ),
                            onPressed: index == 0
                                ? null
                                : () => _moveToTop(index),
                            tooltip: 'Move to top',
                          ),
                          IconButton(
                            icon: const Icon(Icons.arrow_upward, size: 20),
                            onPressed: index == 0 ? null : () => _moveUp(index),
                            tooltip: 'Move up',
                          ),
                          IconButton(
                            icon: const Icon(Icons.arrow_downward, size: 20),
                            onPressed: index == _scripts.length - 1
                                ? null
                                : () => _moveDown(index),
                            tooltip: 'Move down',
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.vertical_align_bottom,
                              size: 20,
                            ),
                            onPressed: index == _scripts.length - 1
                                ? null
                                : () => _moveToBottom(index),
                            tooltip: 'Move to bottom',
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(_scripts),
                  child: const Text('Save Order'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
