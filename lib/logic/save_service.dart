import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io' show File;
import 'game_state.dart';

class SaveService {
  static const String _salt = "YouShouldn'tTryToCheat";

  // --- Deterministic Serialization ---

  static String _toDeterministicJson(dynamic object) {
    return const JsonEncoder().convert(_prepareForHash(object));
  }

  static dynamic _prepareForHash(dynamic object) {
    if (object == null) return null;
    if (object is bool) return object;
    if (object is String) return object;
    
    if (object is Map) {
      var sortedKeys = object.keys.toList().map((e) => e.toString()).toList()..sort();
      var result = <String, dynamic>{};
      for (var key in sortedKeys) {
        result[key] = _prepareForHash(object[key]);
      }
      return result;
    } else if (object is List) {
      return object.map((e) => _prepareForHash(e)).toList();
    } else if (object is num) {
      if (object == object.toInt().toDouble()) {
        return object.toInt();
      }
      return double.parse(object.toStringAsFixed(8));
    }
    return object.toString();
  }

  static String generateSaveString(Map<String, dynamic> data) {
    String deterministicJson = _toDeterministicJson(data);
    String base64Payload = base64.encode(utf8.encode(deterministicJson));
    String sha256Hash = sha256.convert(utf8.encode(base64Payload)).toString();
    String finalHash = sha512.convert(utf8.encode(sha256Hash + _salt)).toString();

    Map<String, dynamic> container = {
      'data': data,
      'hash': finalHash,
    };
    
    return const JsonEncoder.withIndent('  ').convert(container);
  }

  // --- Saving ---

  static Future<void> exportToFile(GameState state) async {
    String saveString = generateSaveString(state.toMap());
    String fileName = "trivia_rpg_save_${state.player.name}.json";
    
    await FilePicker.saveFile(
      fileName: fileName,
      bytes: Uint8List.fromList(utf8.encode(saveString)),
    );
  }

  // --- Loading ---

  static Future<Map<String, dynamic>?> loadFromPicker(Function(String) log) async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        String content;
        if (kIsWeb) {
          final bytes = result.files.first.bytes;
          if (bytes == null) throw Exception("No bytes received from file picker.");
          content = utf8.decode(bytes);
        } else {
          final path = result.files.single.path;
          if (path == null) throw Exception("No path received from file picker.");
          File file = File(path);
          content = await file.readAsString();
        }
        return _verifyAndParse(content, log);
      }
    } catch (e) {
      log("PICKER ERROR: $e");
    }
    return null;
  }

  static Map<String, dynamic>? _verifyAndParse(String saveString, Function(String) log) {
    try {
      Map<String, dynamic> container = Map<String, dynamic>.from(json.decode(saveString.trim()));
      Map<String, dynamic> data = Map<String, dynamic>.from(container['data']);
      String storedHash = container['hash'];
      
      String deterministicJson = _toDeterministicJson(data);
      String base64Payload = base64.encode(utf8.encode(deterministicJson));
      
      String sha256Hash = sha256.convert(utf8.encode(base64Payload)).toString();
      String calculatedHash = sha512.convert(utf8.encode(sha256Hash + _salt)).toString();
      
      if (storedHash == calculatedHash) {
        return data;
      } else {
        log("SECURITY ALERT: Hash Mismatch!");
        log("Exp: ${storedHash.substring(0, 10)}...");
        log("Act: ${calculatedHash.substring(0, 10)}...");
        return null; 
      }
    } catch (e) {
      log("SAVE LOAD ERROR: $e");
      return null;
    }
  }
}
