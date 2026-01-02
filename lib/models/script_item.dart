import 'dart:convert';
import 'package:flutter/material.dart';

enum ScriptType {
  bat,
  cmd,
  powershell,
  nodejs,
  python,
  other,
}

class ScriptItem {
  final String id;
  String name;
  String scriptPath;
  String? arguments;
  ScriptType scriptType;
  IconData icon;
  Color color;
  String? workingDirectory;

  ScriptItem({
    required this.id,
    required this.name,
    required this.scriptPath,
    this.arguments,
    required this.scriptType,
    this.icon = Icons.play_circle_fill,
    this.color = Colors.blue,
    this.workingDirectory,
  });

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'scriptPath': scriptPath,
      'arguments': arguments,
      'scriptType': scriptType.name,
      'iconCodePoint': icon.codePoint,
      'colorValue': color.value,
      'workingDirectory': workingDirectory,
    };
  }

  // Create from JSON
  factory ScriptItem.fromJson(Map<String, dynamic> json) {
    return ScriptItem(
      id: json['id'] as String,
      name: json['name'] as String,
      scriptPath: json['scriptPath'] as String,
      arguments: json['arguments'] as String?,
      scriptType: ScriptType.values.firstWhere(
        (e) => e.name == json['scriptType'],
        orElse: () => ScriptType.other,
      ),
      icon: IconData(
        json['iconCodePoint'] as int,
        fontFamily: 'MaterialIcons',
      ),
      color: Color(json['colorValue'] as int),
      workingDirectory: json['workingDirectory'] as String?,
    );
  }

  ScriptItem copyWith({
    String? name,
    String? scriptPath,
    String? arguments,
    ScriptType? scriptType,
    IconData? icon,
    Color? color,
    String? workingDirectory,
  }) {
    return ScriptItem(
      id: id,
      name: name ?? this.name,
      scriptPath: scriptPath ?? this.scriptPath,
      arguments: arguments ?? this.arguments,
      scriptType: scriptType ?? this.scriptType,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      workingDirectory: workingDirectory ?? this.workingDirectory,
    );
  }
}
