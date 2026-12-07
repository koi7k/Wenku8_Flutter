import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_ui.dart';
import 'feature_pages.dart';

/// 「书源」页：这个小说框架的入口枢纽，无需登录注册。
/// 内置轻小说文库在线源；本地书库（含 TXT/EPUB 与网盘导入）在「本地」页完成。
class SourceImportPage extends StatelessWidget {
  const SourceImportPage({
    super.key,
    required this.onOpenWenku,
    required this.onOpenLocal,
    this.showHeader = true,
  });

  final VoidCallback onOpenWenku, onOpenLocal;
  final bool showHeader;

  Widget buildHeader(BuildContext context) => const Align(
    alignment: Alignment.centerLeft,
    child: ArchiveMasthead(title: '书源', code: 'SOURCES / IMPORT'),
  );

  @override
  Widget build(BuildContext context) => GlassHeaderLayout(
    showHeader: showHeader,
    header: buildHeader(context),
    body: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          key: const PageStorageKey('source-import-page'),
          padding: featurePadding(context).copyWith(
            bottom: MediaQuery.paddingOf(context).bottom + 120,
          ),
          children: [
            const AppText(
              '无需登录注册。选择书源即可浏览与阅读：内置轻小说文库在线源，本地书库支持导入 TXT / EPUB 与网盘书籍。',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
            const SizedBox(height: 20),
            FeatureEntry(
              key: const ValueKey('source-wenku'),
              title: '轻小说文库',
              subtitle: '内置在线书源 · 免登录搜索与阅读',
              icon: CupertinoIcons.globe,
              onTap: onOpenWenku,
            ),
            const SizedBox(height: 14),
            FeatureEntry(
              key: const ValueKey('source-local'),
              title: '本地书库',
              subtitle: '导入 TXT / EPUB，或从网盘、NAS 导入书籍',
              icon: CupertinoIcons.folder,
              onTap: onOpenLocal,
            ),
            const SizedBox(height: 24),
            const AppText(
              '更多书源（OPDS、规则书源）将在后续版本开放。',
              style: TextStyle(fontSize: 12, height: 1.5),
            ),
          ],
        ),
      ),
    ),
  );
}