import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'reader_preferences.dart';

/// 一份可导入/导出的阅读排版预设：排版字段 + 字体大小 + 行距。
/// 字体大小与行距不存放在 [ReaderPreferences] 里，故随预设一并携带。
class ReaderStylePreset {
  const ReaderStylePreset(
    this.name,
    this.preferences, {
    this.fontSize = 18,
    this.lineHeight = 1.6,
  });

  final String name;
  final ReaderPreferences preferences;
  final double fontSize, lineHeight;

  Map<String, Object?> toJson() => {
    'name': name,
    'fontSize': fontSize,
    'lineHeight': lineHeight,
    'preferences': preferences.toJson(),
  };

  static ReaderStylePreset fromJson(Map<String, dynamic> json) =>
      ReaderStylePreset(
        json['name'] is String ? json['name'] as String : '导入排版',
        ReaderPreferences.fromJson(
          json['preferences'] is Map<String, dynamic>
              ? json['preferences'] as Map<String, dynamic>
              : const {},
        ),
        fontSize: (json['fontSize'] as num?)?.toDouble() ?? 18.0,
        lineHeight: (json['lineHeight'] as num?)?.toDouble() ?? 1.6,
      );
}

/// 内置排版预设，供阅读设置「排版预设」一键应用。
final List<ReaderStylePreset> builtInReaderPresets = [
  ReaderStylePreset(
    '番茄排版',
    const ReaderPreferences().copyWith(
      indent: true,
      justify: true,
      paragraphGap: 10,
      margin: 20,
    ),
    fontSize: 18,
    lineHeight: 1.6,
  ),
  ReaderStylePreset(
    '经典',
    const ReaderPreferences(),
    fontSize: 17,
    lineHeight: 1.6,
  ),
  ReaderStylePreset(
    '护眼',
    const ReaderPreferences().copyWith(paper: ReaderPaper.sage),
    fontSize: 18,
    lineHeight: 1.7,
  ),
  ReaderStylePreset(
    '夜读',
    const ReaderPreferences().copyWith(paper: ReaderPaper.night),
    fontSize: 18,
    lineHeight: 1.7,
  ),
];

const _importedPresetsKey = 'importedReaderPresets';

/// 用户从排版文件夹导入的预设，与内置预设分开持久化。
Future<List<ReaderStylePreset>> loadImportedPresets() async {
  final prefs = await SharedPreferences.getInstance();
  final text = prefs.getString(_importedPresetsKey);
  if (text == null || text.isEmpty) return const [];
  try {
    final list = jsonDecode(text) as List;
    return [
      for (final item in list)
        if (item is Map)
          ReaderStylePreset.fromJson(Map<String, dynamic>.from(item)),
    ];
  } catch (_) {
    return const [];
  }
}

Future<void> saveImportedPresets(List<ReaderStylePreset> presets) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
    _importedPresetsKey,
    jsonEncode([for (final p in presets) p.toJson()]),
  );
}