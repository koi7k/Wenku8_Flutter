import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'reader_preferences.dart';

/// 一份可导入/导出的阅读排版预设。
///
/// 字号与行距不存放在 [ReaderPreferences] 里，故随预设一并携带。
/// [paragraphGapRatio] 是段间距相对字号的比值：App 的段落间距是绝对像素，
/// 用比值存储才能在用户改字号后仍然保持「段距 > 行距空隙」的正确比例。
class ReaderStylePreset {
  const ReaderStylePreset(
    this.name,
    this.preferences, {
    this.fontSize = 18,
    this.lineHeight = 1.5,
    this.paragraphGapRatio = .8,
  });

  final String name;
  final ReaderPreferences preferences;
  final double fontSize, lineHeight, paragraphGapRatio;

  /// 按当前字号换算出的段间距像素。
  double gapForFont(double font) =>
      (font * paragraphGapRatio).clamp(0.0, 48.0).toDouble();

  /// 把预设套到实际排版上：段距用当前字号换算，其余字段沿用。
  ReaderPreferences preferencesForFont(double font) =>
      preferences.copyWith(paragraphGap: gapForFont(font));

  Map<String, Object?> toJson() => {
    'name': name,
    'fontSize': fontSize,
    'lineHeight': lineHeight,
    'paragraphGapRatio': paragraphGapRatio,
    'preferences': preferences.toJson(),
  };

  static ReaderStylePreset fromJson(Map<String, dynamic> json) {
    final prefs = ReaderPreferences.fromJson(
      json['preferences'] is Map<String, dynamic>
          ? json['preferences'] as Map<String, dynamic>
          : const {},
    );
    final font = (json['fontSize'] as num?)?.toDouble() ?? 18.0;
    return ReaderStylePreset(
      json['name'] is String ? json['name'] as String : '导入排版',
      prefs,
      fontSize: font,
      lineHeight: (json['lineHeight'] as num?)?.toDouble() ?? 1.5,
      // 旧记录没有 ratio 时，用已存的段距像素反推一个比值。
      paragraphGapRatio:
          (json['paragraphGapRatio'] as num?)?.toDouble() ??
          (font <= 0 ? .8 : (prefs.paragraphGap / font).clamp(0.0, 1.2)),
    );
  }
}

/// 番茄系排版：行距收敛、段距明显（段 > 行间空隙）、首行缩进 2 字、两端对齐。
ReaderStylePreset _tomato(
  String name, {
  required double fontSize,
  required double lineHeight,
  required double gapRatio,
  required double margin,
}) => ReaderStylePreset(
  name,
  const ReaderPreferences().copyWith(
    indent: true,
    justify: true,
    margin: margin,
  ),
  fontSize: fontSize,
  lineHeight: lineHeight,
  paragraphGapRatio: gapRatio,
);

/// 内置排版预设，供阅读设置「排版预设」一键应用。
final List<ReaderStylePreset> builtInReaderPresets = [
  _tomato(
    '番茄排版',
    fontSize: 18,
    lineHeight: 1.5,
    gapRatio: .8,
    margin: 22,
  ),
  _tomato(
    '番茄排版 · 紧凑',
    fontSize: 17,
    lineHeight: 1.4,
    gapRatio: .55,
    margin: 20,
  ),
  _tomato(
    '番茄排版 · 宽松',
    fontSize: 19,
    lineHeight: 1.6,
    gapRatio: 1.0,
    margin: 24,
  ),
  ReaderStylePreset(
    '经典',
    const ReaderPreferences(),
    fontSize: 17,
    lineHeight: 1.5,
    paragraphGapRatio: .7,
  ),
  ReaderStylePreset(
    '护眼',
    const ReaderPreferences().copyWith(paper: ReaderPaper.sage),
    fontSize: 18,
    lineHeight: 1.6,
    paragraphGapRatio: .8,
  ),
  ReaderStylePreset(
    '夜读',
    const ReaderPreferences().copyWith(paper: ReaderPaper.night),
    fontSize: 18,
    lineHeight: 1.6,
    paragraphGapRatio: .8,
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