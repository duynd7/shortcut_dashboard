import 'dart:io';
import 'dart:async';
import 'package:path/path.dart' as path;
import '../models/script_item.dart';

class ScriptRunner {
  // Execute a script based on its type
  static Future<ScriptExecutionResult> runScript(
    ScriptItem script, {
    Function(String)? onOutput,
  }) async {
    try {
      String executable;
      List<String> args = [];

      // Determine the executor based on script type
      switch (script.scriptType) {
        case ScriptType.bat:
        case ScriptType.cmd:
          executable = 'cmd.exe';
          args = ['/c', script.scriptPath];
          break;

        case ScriptType.powershell:
          executable = 'powershell.exe';
          args = ['-ExecutionPolicy', 'Bypass', '-File', script.scriptPath];
          break;

        case ScriptType.nodejs:
          executable = 'node';
          args = [script.scriptPath];
          break;

        case ScriptType.python:
          executable = 'python';
          args = [script.scriptPath];
          break;

        case ScriptType.other:
          // For other types, try to execute directly
          executable = script.scriptPath;
          break;
      }

      // Add additional arguments if specified
      if (script.arguments != null && script.arguments!.isNotEmpty) {
        args.addAll(script.arguments!.split(' '));
      }

      // Determine working directory
      String workingDir =
          script.workingDirectory ?? path.dirname(script.scriptPath);

      // Start the process
      final process = await Process.start(
        executable,
        args,
        workingDirectory: workingDir,
        runInShell: true,
      );

      // Capture output if callback provided
      if (onOutput != null) {
        process.stdout.transform(const SystemEncoding().decoder).listen((data) {
          onOutput(data);
        });

        process.stderr.transform(const SystemEncoding().decoder).listen((data) {
          onOutput('[ERROR] $data');
        });
      }

      return ScriptExecutionResult(
        success: true,
        message: 'Script "${script.name}" started successfully',
        processId: process.pid,
        process: process,
      );
    } catch (e) {
      return ScriptExecutionResult(
        success: false,
        message: 'Error running script: $e',
      );
    }
  }

  // Get script type from file extension
  static ScriptType getScriptTypeFromPath(String filePath) {
    final extension = path.extension(filePath).toLowerCase();

    switch (extension) {
      case '.bat':
        return ScriptType.bat;
      case '.cmd':
        return ScriptType.cmd;
      case '.ps1':
        return ScriptType.powershell;
      case '.js':
        return ScriptType.nodejs;
      case '.py':
        return ScriptType.python;
      default:
        return ScriptType.other;
    }
  }
}

class ScriptExecutionResult {
  final bool success;
  final String message;
  final int? processId;
  final Process? process;

  ScriptExecutionResult({
    required this.success,
    required this.message,
    this.processId,
    this.process,
  });
}
