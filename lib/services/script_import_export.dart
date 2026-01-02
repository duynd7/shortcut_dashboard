import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import '../models/script_item.dart';

class ScriptImportExport {
  // Export scripts to a JSON file
  static Future<bool> exportScripts(
    List<ScriptItem> scripts, {
    String? filePath,
    String? profileName,
  }) async {
    try {
      String? savePath = filePath;

      if (savePath == null) {
        // Ask user where to save
        final defaultName = profileName != null
            ? 'shortcuts_${profileName.toLowerCase().replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.json'
            : 'shortcuts_dashboard_${DateTime.now().millisecondsSinceEpoch}.json';

        savePath = await FilePicker.platform.saveFile(
          dialogTitle: 'Export Scripts',
          fileName: defaultName,
          type: FileType.custom,
          allowedExtensions: ['json'],
        );

        if (savePath == null) {
          return false; // User cancelled
        }
      }

      // Convert scripts to JSON
      final jsonData = {
        'version': '1.0',
        'exportDate': DateTime.now().toIso8601String(),
        'profileName': profileName,
        'scripts': scripts.map((s) => s.toJson()).toList(),
      };

      final jsonString = const JsonEncoder.withIndent('  ').convert(jsonData);

      // Write to file
      final file = File(savePath);
      await file.writeAsString(jsonString);

      return true;
    } catch (e) {
      print('Error exporting scripts: $e');
      return false;
    }
  }

  // Import scripts from a JSON file
  static Future<List<ScriptItem>?> importScripts() async {
    try {
      // Ask user to select file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        dialogTitle: 'Import Scripts',
      );

      if (result == null || result.files.single.path == null) {
        return null; // User cancelled
      }

      final filePath = result.files.single.path!;
      final file = File(filePath);

      // Read and parse JSON
      final jsonString = await file.readAsString();
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;

      // Extract scripts array
      final scriptsList = jsonData['scripts'] as List<dynamic>;
      final scripts = scriptsList
          .map((json) => ScriptItem.fromJson(json as Map<String, dynamic>))
          .toList();

      return scripts;
    } catch (e) {
      print('Error importing scripts: $e');
      return null;
    }
  }
}
