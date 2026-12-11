import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

abstract class Repository {
  Future<Snapshot> load();
  Future<void> save(Snapshot snapshot);
}

class MemoryRepository implements Repository {
  MemoryRepository([Snapshot? initial])
      : snapshot = initial ?? Snapshot.empty();

  Snapshot snapshot;

  @override
  Future<Snapshot> load() async => snapshot;

  @override
  Future<void> save(Snapshot snapshot) async {
    this.snapshot = snapshot;
  }
}

class PrefsRepository implements Repository {
  PrefsRepository(this._prefs);

  static const _key = 'porovnu.v1';
  final SharedPreferences _prefs;

  static Future<PrefsRepository> open() async {
    return PrefsRepository(await SharedPreferences.getInstance());
  }

  @override
  Future<Snapshot> load() async => Snapshot.decode(_prefs.getString(_key));

  @override
  Future<void> save(Snapshot snapshot) async {
    await _prefs.setString(_key, jsonEncode(snapshot.toJson()));
  }
}
