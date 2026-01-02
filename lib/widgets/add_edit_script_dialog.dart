import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../models/script_item.dart';
import '../services/script_runner.dart';

class AddEditScriptDialog extends StatefulWidget {
  final ScriptItem? existingScript;

  const AddEditScriptDialog({super.key, this.existingScript});

  @override
  State<AddEditScriptDialog> createState() => _AddEditScriptDialogState();
}

class _AddEditScriptDialogState extends State<AddEditScriptDialog> {
  late TextEditingController _nameController;
  late TextEditingController _pathController;
  late TextEditingController _argsController;
  late TextEditingController _workingDirController;
  
  late ScriptType _selectedType;
  late IconData _selectedIcon;
  late Color _selectedColor;

  final List<IconData> _availableIcons = [
    Icons.play_circle_fill,
    Icons.terminal,
    Icons.code,
    Icons.rocket_launch,
    Icons.bolt,
    Icons.build,
    Icons.star,
    Icons.favorite,
    Icons.lightbulb,
    Icons.settings,
    Icons.folder,
    Icons.description,
    Icons.dashboard,
    Icons.widgets,
    Icons.apps,
  ];

  final List<Color> _availableColors = [
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.pink,
    Colors.amber,
    Colors.indigo,
    Colors.cyan,
    Colors.deepOrange,
    Colors.lime,
  ];

  @override
  void initState() {
    super.initState();
    
    _nameController = TextEditingController(text: widget.existingScript?.name ?? '');
    _pathController = TextEditingController(text: widget.existingScript?.scriptPath ?? '');
    _argsController = TextEditingController(text: widget.existingScript?.arguments ?? '');
    _workingDirController = TextEditingController(text: widget.existingScript?.workingDirectory ?? '');
    
    _selectedType = widget.existingScript?.scriptType ?? ScriptType.bat;
    _selectedIcon = widget.existingScript?.icon ?? Icons.play_circle_fill;
    _selectedColor = widget.existingScript?.color ?? Colors.blue;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _pathController.dispose();
    _argsController.dispose();
    _workingDirController.dispose();
    super.dispose();
  }

  Future<void> _pickScriptFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: false,
    );

    if (result != null && result.files.single.path != null) {
      final filePath = result.files.single.path!;
      _pathController.text = filePath;
      
      // Auto-detect script type
      final detectedType = ScriptRunner.getScriptTypeFromPath(filePath);
      setState(() {
        _selectedType = detectedType;
      });
      
      // Auto-fill name if empty
      if (_nameController.text.isEmpty) {
        final fileName = filePath.split('\\').last.split('.').first;
        _nameController.text = fileName;
      }
    }
  }

  void _saveScript() {
    if (_nameController.text.isEmpty || _pathController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name and script path are required')),
      );
      return;
    }

    final script = ScriptItem(
      id: widget.existingScript?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      scriptPath: _pathController.text,
      arguments: _argsController.text.isEmpty ? null : _argsController.text,
      scriptType: _selectedType,
      icon: _selectedIcon,
      color: _selectedColor,
      workingDirectory: _workingDirController.text.isEmpty ? null : _workingDirController.text,
    );

    Navigator.of(context).pop(script);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.existingScript == null ? 'Add New Script' : 'Edit Script',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              
              // Script Name
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Script Name *',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., Build Project',
                ),
              ),
              const SizedBox(height: 16),
              
              // Script Path
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _pathController,
                      decoration: const InputDecoration(
                        labelText: 'Script Path *',
                        border: OutlineInputBorder(),
                        hintText: 'e.g., C:\\scripts\\build.bat',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _pickScriptFile,
                    icon: const Icon(Icons.folder_open),
                    label: const Text('Browse'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Script Type
              DropdownButtonFormField<ScriptType>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Script Type',
                  border: OutlineInputBorder(),
                ),
                items: ScriptType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.name.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedType = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              
              // Arguments
              TextField(
                controller: _argsController,
                decoration: const InputDecoration(
                  labelText: 'Arguments (optional)',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., --verbose --output ./dist',
                ),
              ),
              const SizedBox(height: 16),
              
              // Working Directory
              TextField(
                controller: _workingDirController,
                decoration: const InputDecoration(
                  labelText: 'Working Directory (optional)',
                  border: OutlineInputBorder(),
                  hintText: 'Leave empty to use script directory',
                ),
              ),
              const SizedBox(height: 24),
              
              // Icon Selection
              Text(
                'Icon',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableIcons.map((icon) {
                  final isSelected = icon == _selectedIcon;
                  return InkWell(
                    onTap: () => setState(() => _selectedIcon = icon),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isSelected ? _selectedColor : Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? _selectedColor : Colors.grey,
                          width: isSelected ? 3 : 1,
                        ),
                      ),
                      child: Icon(
                        icon,
                        color: isSelected ? Colors.white : Colors.grey[700],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              
              // Color Selection
              Text(
                'Color',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableColors.map((color) {
                  final isSelected = color == _selectedColor;
                  return InkWell(
                    onTap: () => setState(() => _selectedColor = color),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? Colors.black : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              
              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _saveScript,
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
