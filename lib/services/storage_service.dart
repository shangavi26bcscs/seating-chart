import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import '../models/classroom.dart';

/// Abstraction for persisting serialized JSON locally.
abstract class LocalStoreBackend {
  Future<String?> read();
  Future<void> write(String data);
}

/// Platform-aware offline backend with zero third-party dependencies.
///
/// On Android, data is atomically persisted inside the app's private
/// `filesDir` via `MethodChannel('com.classseat/storage')`.
/// On other platforms (e.g., unit tests or desktop), it safely falls back to a
/// local file in the system temp directory.
class PlatformStoreBackend implements LocalStoreBackend {
  static const MethodChannel _channel = MethodChannel('com.classseat/storage');
  static const String _fallbackFileName = 'classseat_charts.json';

  @override
  Future<String?> read() async {
    try {
      return await _channel.invokeMethod<String>('read');
    } on MissingPluginException {
      return _fallbackFile().existsSync()
          ? _fallbackFile().readAsString()
          : null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> write(String data) async {
    try {
      await _channel.invokeMethod<bool>('write', {'data': data});
    } on MissingPluginException {
      final file = _fallbackFile();
      await file.writeAsString(data, flush: true);
    }
  }

  File _fallbackFile() {
    return File('${Directory.systemTemp.path}${Platform.pathSeparator}$_fallbackFileName');
  }
}

/// Manages offline saving, loading, updating, and deleting of classroom charts.
class StorageService {
  StorageService({LocalStoreBackend? backend})
      : _backend = backend ?? PlatformStoreBackend();

  final LocalStoreBackend _backend;

  /// Loads all saved classroom charts ordered by most recently updated first.
  Future<List<Classroom>> loadClassrooms() async {
    final raw = await _backend.read();
    if (raw == null || raw.trim().isEmpty) {
      return <Classroom>[];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        return <Classroom>[];
      }
      final classrooms = decoded
          .whereType<Map<String, dynamic>>()
          .map(Classroom.fromJson)
          .toList();
      classrooms.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return classrooms;
    } on FormatException {
      return <Classroom>[];
    }
  }

  /// Inserts a new classroom or updates an existing classroom with the same ID.
  ///
  /// Returns the saved [Classroom] with an updated `updatedAt` timestamp.
  Future<Classroom> saveClassroom(Classroom classroom) async {
    final existing = await loadClassrooms();
    final stamped = classroom.copyWith(updatedAt: DateTime.now());
    final index = existing.indexWhere((item) => item.id == stamped.id);

    if (index >= 0) {
      existing[index] = stamped;
    } else {
      existing.insert(0, stamped);
    }

    await _persistAll(existing);
    return stamped;
  }

  /// Deletes the classroom matching [classroomId] from local storage.
  Future<void> deleteClassroom(String classroomId) async {
    final existing = await loadClassrooms();
    existing.removeWhere((item) => item.id == classroomId);
    await _persistAll(existing);
  }

  /// Returns `true` if a classroom with [classroomId] already exists locally.
  Future<bool> exists(String classroomId) async {
    final existing = await loadClassrooms();
    return existing.any((item) => item.id == classroomId);
  }

  Future<void> _persistAll(List<Classroom> classrooms) async {
    classrooms.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final encoded = jsonEncode(classrooms.map((c) => c.toJson()).toList());
    await _backend.write(encoded);
  }
}
