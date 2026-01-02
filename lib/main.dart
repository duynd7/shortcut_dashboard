import 'package:flutter/material.dart';
import 'models/script_item.dart';
import 'models/profile.dart';
import 'services/script_storage.dart';
import 'services/script_runner.dart';
import 'services/script_import_export.dart';
import 'widgets/add_edit_script_dialog.dart';
import 'widgets/script_log_viewer.dart';
import 'widgets/profile_management_dialog.dart';
import 'widgets/reorder_scripts_dialog.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shortcut Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const ShortcutsDashboard(),
    );
  }
}

class ShortcutsDashboard extends StatefulWidget {
  const ShortcutsDashboard({super.key});

  @override
  State<ShortcutsDashboard> createState() => _ShortcutsDashboardState();
}

class _ShortcutsDashboardState extends State<ShortcutsDashboard> {
  List<ScriptItem> _scripts = [];
  List<Profile> _profiles = [];
  Profile? _activeProfile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await _loadProfiles();
    await _loadScripts();
    setState(() => _isLoading = false);
  }

  Future<void> _loadProfiles() async {
    _profiles = await ScriptStorage.loadProfiles();
    final activeProfileId = await ScriptStorage.getActiveProfileId();
    _activeProfile = _profiles.firstWhere(
      (p) => p.id == activeProfileId,
      orElse: () => _profiles.first,
    );
  }

  Future<void> _loadScripts() async {
    final scripts = await ScriptStorage.loadScripts();
    if (mounted) {
      setState(() {
        _scripts = scripts;
      });
    }
  }

  Future<void> _saveScripts() async {
    await ScriptStorage.saveScripts(_scripts);
  }

  Future<void> _addScript() async {
    final result = await showDialog<ScriptItem>(
      context: context,
      builder: (context) => const AddEditScriptDialog(),
    );

    if (result != null) {
      setState(() {
        _scripts.add(result);
      });
      await _saveScripts();
    }
  }

  Future<void> _editScript(int index) async {
    final result = await showDialog<ScriptItem>(
      context: context,
      builder: (context) =>
          AddEditScriptDialog(existingScript: _scripts[index]),
    );

    if (result != null) {
      setState(() {
        _scripts[index] = result;
      });
      await _saveScripts();
    }
  }

  Future<void> _deleteScript(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Script'),
        content: Text(
          'Are you sure you want to delete "${_scripts[index].name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _scripts.removeAt(index);
      });
      await _saveScripts();
    }
  }

  Future<void> _runScript(ScriptItem script) async {
    // Show log viewer dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ScriptLogViewer(
        script: script,
        onOutputCallback: (addLogCallback) async {
          final result = await ScriptRunner.runScript(
            script,
            onOutput: addLogCallback,
          );

          if (result.success) {
            addLogCallback(
              '\n=== Script started successfully (PID: ${result.processId}) ===\n',
            );
          } else {
            addLogCallback('\n[ERROR] ${result.message}\n');
          }
        },
      ),
    );
  }

  Future<void> _exportScripts() async {
    final success = await ScriptImportExport.exportScripts(
      _scripts,
      profileName: _activeProfile?.name,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Scripts from "${_activeProfile?.name}" exported successfully!'
              : 'Export cancelled',
        ),
        backgroundColor: success ? Colors.green : Colors.orange,
      ),
    );
  }

  Future<void> _importScripts() async {
    final importedScripts = await ScriptImportExport.importScripts();

    if (!mounted) return;

    if (importedScripts == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Import cancelled')));
      return;
    }

    // Ask user if they want to merge or replace
    final shouldMerge = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import Scripts'),
        content: Text(
          'Found ${importedScripts.length} script(s).\n\n'
          'Do you want to merge with existing scripts or replace all?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Replace All'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Merge'),
          ),
        ],
      ),
    );

    if (shouldMerge == null) return;

    setState(() {
      if (shouldMerge) {
        // Merge: add imported scripts to existing ones
        _scripts.addAll(importedScripts);
      } else {
        // Replace: use only imported scripts
        _scripts = importedScripts;
      }
    });

    await _saveScripts();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          shouldMerge
              ? 'Added ${importedScripts.length} scripts!'
              : 'Replaced with ${importedScripts.length} scripts!',
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _reorderScripts() async {
    if (_scripts.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No scripts to reorder')));
      return;
    }

    final reorderedScripts = await showDialog<List<ScriptItem>>(
      context: context,
      builder: (context) => ReorderScriptsDialog(scripts: _scripts),
    );

    if (reorderedScripts != null) {
      setState(() {
        _scripts = reorderedScripts;
      });
      await _saveScripts();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Scripts reordered successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _switchProfile(Profile profile) async {
    await ScriptStorage.setActiveProfile(profile.id);
    setState(() {
      _activeProfile = profile;
    });
    await _loadScripts();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Switched to profile: ${profile.name}'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _manageProfiles() async {
    final result = await showDialog<List<Profile>>(
      context: context,
      builder: (context) => ProfileManagementDialog(
        profiles: _profiles,
        activeProfileId: _activeProfile?.id ?? 'default',
      ),
    );

    if (result != null) {
      await ScriptStorage.saveProfiles(result);

      // Check if active profile was deleted
      final activeStillExists = result.any((p) => p.id == _activeProfile?.id);
      if (!activeStillExists) {
        await ScriptStorage.setActiveProfile('default');
      }

      await _loadData();
    }
  }

  void _showProfileSwitcher() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.folder_special),
                  const SizedBox(width: 8),
                  Text(
                    'Switch Profile',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ..._profiles.map((profile) {
              final isActive = profile.id == _activeProfile?.id;
              return ListTile(
                leading: Icon(
                  isActive ? Icons.folder_open : Icons.folder,
                  color: isActive ? Colors.blue : null,
                ),
                title: Text(
                  profile.name,
                  style: TextStyle(
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                subtitle: profile.description != null
                    ? Text(profile.description!)
                    : null,
                trailing: isActive
                    ? const Icon(Icons.check, color: Colors.blue)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  _switchProfile(profile);
                },
              );
            }).toList(),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Manage Profiles'),
              onTap: () {
                Navigator.pop(context);
                _manageProfiles();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Shortcut Dashboard'),
            if (_activeProfile != null) ...[
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.folder, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      _activeProfile!.name,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz),
            onPressed: _showProfileSwitcher,
            tooltip: 'Switch Profile',
          ),
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: _reorderScripts,
            tooltip: 'Reorder Scripts',
          ),
          IconButton(
            icon: const Icon(Icons.file_upload),
            onPressed: _exportScripts,
            tooltip: 'Export Scripts',
          ),
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: _importScripts,
            tooltip: 'Import Scripts',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Reload',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _scripts.isEmpty
          ? _buildEmptyState()
          : _buildScriptsGrid(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addScript,
        icon: const Icon(Icons.add),
        label: const Text('Add Script'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.terminal, size: 100, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No scripts yet',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Click the + button to add your first script',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildScriptsGrid() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          childAspectRatio: 1,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: _scripts.length,
        itemBuilder: (context, index) {
          return _buildScriptCard(_scripts[index], index);
        },
      ),
    );
  }

  Widget _buildScriptCard(ScriptItem script, int index) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _runScript(script),
        onLongPress: () => _showScriptOptions(index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [script.color, script.color.withOpacity(0.7)],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              // Main content
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(script.icon, size: 48, color: Colors.white),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        script.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        script.scriptType.name.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Options button
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  icon: const Icon(
                    Icons.more_vert,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () => _showScriptOptions(index),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showScriptOptions(int index) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.play_arrow),
              title: const Text('Run Script'),
              onTap: () {
                Navigator.pop(context);
                _runScript(_scripts[index]);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                _editScript(index);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _deleteScript(index);
              },
            ),
          ],
        ),
      ),
    );
  }
}
