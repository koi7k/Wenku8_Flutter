import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart' show Color;

import 'reader_presets.dart';
import 'reader_preferences.dart';

/// 从「阅读(Legado)」导出的排版 zip（内含 readConfig.json）解析成 App 排版预设。
/// 默认依次尝试 `/sdcard/排版`、`/storage/emulated/0/排版`，可传入自定义目录。
Future<List<ReaderStylePreset>> importLayoutFolder([String? root]) async {
  final dir = await resolveLayoutDir(root);
  if (dir == null) return const [];
  final zips = <File>[];
  await for (final entry in dir.list(recursive: true, followLinks: false)) {
    if (entry is File && entry.path.toLowerCase().endsWith('.zip')) {
      zips.add(entry);
    }
  }
  final out = <ReaderStylePreset>[];
  for (final zip in zips) {
    try {
      final preset = await readSchemeFromZip(zip);
      if (preset != null) out.add(preset);
    } catch (_) {
      // 单个 zip 解析失败不影响其它方案。
    }
  }
  return out;
}

Future<Directory?> resolveLayoutDir([String? root]) async {
  final candidates = root != null
      ? [root]
      : const ['/sdcard/排版', '/storage/emulated/0/排版'];
  for (final candidate in candidates) {
    final dir = Directory(candidate);
    try {
      if (await dir.exists()) return dir;
    } catch (_) {
      // 某些设备上直接访问共享存储会抛权限异常，继续尝试下一个。
    }
  }
  return null;
}

Future<ReaderStylePreset?> readSchemeFromZip(File zip) async {
  final bytes = await zip.readAsBytes();
  final archive = ZipDecoder().decodeBytes(bytes);
  for (final file in archive) {
    if (!file.isFile) continue;
    if (!file.name.endsWith('readConfig.json')) continue;
    final content = file.content;
    if (content is! List<int>) continue;
    final text = utf8.decode(content);
    final json = jsonDecode(text);
    if (json is! Map) return null;
    final fallbackName = _zipBaseName(zip.path);
    return legadoToPreset(Map<String, dynamic>.from(json), fallbackName);
  }
  return null;
}

String _zipBaseName(String path) =>
    path.split('/').last.replaceFirst(RegExp(r'\.zip$', caseSensitive: false), '');

/// 把 Legado `readConfig.json` 映射成本 App 的 [ReaderStylePreset]。
/// 只还原字号/行距/段距/页边距/首行缩进/背景色（近似），忽略 Legado 特有项。
ReaderStylePreset legadoToPreset(Map<String, dynamic> c, [String? fallbackName]) {
  final fontSize = ((c['textSize'] as num?)?.toDouble() ?? 18.0).clamp(15.0, 27.0);
  final lineSpacingExtra = (c['lineSpacingExtra'] as num?)?.toDouble() ?? 0.0;
  // Legado 的 lineSpacingExtra 是行间额外像素，换算成 App 的 height 倍数。
  final lineHeight =
      ((fontSize + lineSpacingExtra) / fontSize).clamp(1.3, 2.2);
  final name = (fallbackName != null && fallbackName.isNotEmpty)
      ? fallbackName
      : ((c['name'] as String?)?.isNotEmpty == true
            ? c['name'] as String
            : '导入排版');
  final paper = nearestPaper(
    (c['bgStr'] as String?) ?? '',
    (c['textColor'] as String?) ?? '',
  );
  // Legado 的段距同样是像素，转成「相对字号的比值」保存，改字号后不失真。
  final gapPx = ((c['paragraphSpacing'] as num?)?.toDouble() ?? 12.0)
      .clamp(0.0, 48.0);
  final gapRatio = fontSize <= 0 ? .8 : (gapPx / fontSize).clamp(0.0, 1.2);
  final preferences = const ReaderPreferences().copyWith(
    paper: paper,
    indent: (c['paragraphIndent'] as String?)?.isNotEmpty == true,
    paragraphGap: gapPx,
    marginLeft: ((c['paddingLeft'] as num?)?.toDouble() ?? 26.0).clamp(0.0, 80.0),
    marginRight: ((c['paddingRight'] as num?)?.toDouble() ?? 26.0).clamp(0.0, 80.0),
    marginTop: ((c['paddingTop'] as num?)?.toDouble() ?? 8.0).clamp(0.0, 80.0),
    marginBottom: ((c['paddingBottom'] as num?)?.toDouble() ?? 8.0).clamp(0.0, 80.0),
  );
  return ReaderStylePreset(
    name,
    preferences,
    fontSize: fontSize.toDouble(),
    lineHeight: lineHeight.toDouble(),
    paragraphGapRatio: gapRatio.toDouble(),
  );
}

/// 按背景/文字色亮度与色相，把任意色近似到本 App 的 4 档预设配色。
ReaderPaper nearestPaper(String bg, String txt) {
  final color = parseHex(bg) ?? parseHex(txt);
  if (color == null) return ReaderPaper.system;
  final lum = color.computeLuminance();
  if (lum < 0.18) return ReaderPaper.night;
  if (lum >= 0.82) return ReaderPaper.milk;
  // 中间亮度：绿色调 → 浅苔；偏红/偏黄 → 羊皮纸；否则奶白。
  final r = color.r, g = color.g, b = color.b;
  return (g >= r && g >= b)
      ? ReaderPaper.sage
      : (r > b)
      ? ReaderPaper.parchment
      : ReaderPaper.milk;
}

Color? parseHex(String value) {
  final match = RegExp(r'#([0-9a-fA-F]{6})').firstMatch(value);
  if (match == null) return null;
  final v = int.parse(match.group(1)!, radix: 16);
  return Color(0xFF000000 | v);
}