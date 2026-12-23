import 'dart:convert';
import 'dart:io';

class DatabaseManager {
  static final DatabaseManager _instance = DatabaseManager._internal();
  factory DatabaseManager() => _instance;
  DatabaseManager._internal();

  late final File _dbFile;
  Map<String, dynamic> _data = {};
  bool _isInitialized = false;

  Future<void> initialize({String? path}) async {
    if (_isInitialized) return;

    final filePath = path ?? 'database/perpustakaan_db.json';
    _dbFile = File(filePath);

    if (await _dbFile.exists()) {
      final content = await _dbFile.readAsString();
      _data = jsonDecode(content) as Map<String, dynamic>;
    } else {
      _data = {
        'users': [],
        'books': [],
        'loans': [],
        'payments': [],
        'accessCodes': [],
        'auditLogs': [],
      };
      await _persist();
    }
    _isInitialized = true;
    print('📦 Database initialized successfully from: ${_dbFile.path}');
  }

  Future<void> _persist() async {
    final encoded = const JsonEncoder.withIndent('  ').convert(_data);
    await _dbFile.writeAsString(encoded);
  }

  List<Map<String, dynamic>> getCollection(String name) {
    final list = _data[name] as List<dynamic>?;
    if (list == null) return [];
    return list.cast<Map<String, dynamic>>();
  }

  Future<void> insert(String collection, Map<String, dynamic> item) async {
    _data.putIfAbsent(collection, () => <dynamic>[]);
    (_data[collection] as List<dynamic>).add(item);
    await _persist();
  }

  Future<bool> update(String collection, String idField, String id, Map<String, dynamic> updatedFields) async {
    final list = (_data[collection] as List<dynamic>?);
    if (list == null) return false;

    final index = list.indexWhere((element) => element[idField]?.toString() == id);
    if (index == -1) return false;

    final existing = list[index] as Map<String, dynamic>;
    list[index] = {...existing, ...updatedFields};
    await _persist();
    return true;
  }

  Future<bool> delete(String collection, String idField, String id) async {
    final list = (_data[collection] as List<dynamic>?);
    if (list == null) return false;

    final initialLen = list.length;
    list.removeWhere((element) => element[idField]?.toString() == id);
    if (list.length != initialLen) {
      await _persist();
      return true;
    }
    return false;
  }
}
