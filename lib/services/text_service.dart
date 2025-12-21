import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

class TextService {
  static late Map<String, dynamic> _texts;

  static Future<void> init() async {
    final raw = await rootBundle.loadString('assets/strings.yaml');
    final doc = loadYaml(raw) as YamlMap;
    _texts = Map<String, dynamic>.from(doc);
  }

  /// Retrieve a text by [key]. If [params] are provided, they will replace
  /// placeholders like `{name}` inside the string.
  static String get(String key, [Map<String, String>? params]) {
    var v = _texts[key] ?? key;
    var out = v.toString();
    if (params != null) {
      params.forEach((k, val) {
        out = out.replaceAll('{$k}', val);
      });
    }
    return out;
  }
}
