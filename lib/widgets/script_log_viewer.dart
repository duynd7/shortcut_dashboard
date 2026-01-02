import 'package:flutter/material.dart';
import '../models/script_item.dart';

class ScriptLogViewer extends StatefulWidget {
  final ScriptItem script;
  final Function(Function(String)) onOutputCallback;

  const ScriptLogViewer({
    super.key,
    required this.script,
    required this.onOutputCallback,
  });

  @override
  State<ScriptLogViewer> createState() => _ScriptLogViewerState();
}

class _ScriptLogViewerState extends State<ScriptLogViewer> {
  final List<String> _logs = [];
  final ScrollController _scrollController = ScrollController();
  bool _autoScroll = true;

  @override
  void initState() {
    super.initState();
    widget.onOutputCallback(_addLog);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _addLog(String message) {
    if (!mounted) return;

    setState(() {
      _logs.add(message);
    });

    // Auto-scroll to bottom if enabled
    if (_autoScroll && _scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  void _clearLogs() {
    setState(() {
      _logs.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.7,
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(widget.script.icon, color: widget.script.color),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.script.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        'Script Output',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _autoScroll ? Icons.arrow_downward : Icons.pause,
                    color: _autoScroll ? Colors.green : Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      _autoScroll = !_autoScroll;
                    });
                  },
                  tooltip: _autoScroll
                      ? 'Auto-scroll enabled'
                      : 'Auto-scroll disabled',
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _clearLogs,
                  tooltip: 'Clear logs',
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Close',
                ),
              ],
            ),
            const Divider(),

            // Log count
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                '${_logs.length} log entries',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),

            // Logs display
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[700]!),
                ),
                child: _logs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.hourglass_empty,
                              size: 48,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Waiting for output...',
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(12),
                        itemCount: _logs.length,
                        itemBuilder: (context, index) {
                          final log = _logs[index];
                          final isError = log.startsWith('[ERROR]');

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.0),
                            child: SelectableText(
                              log,
                              style: TextStyle(
                                fontFamily: 'Courier',
                                fontSize: 12,
                                color: isError
                                    ? Colors.red[300]
                                    : Colors.green[300],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),

            // Footer info
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'The script is running in the background. This window shows its output.',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
