import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_ui.dart';
import 'feature_pages.dart';

/// 「书源」页：管理这个小说框架的书源。
/// 底部「本地」页负责本地书籍导入。
class SourceHomePage extends StatelessWidget {
  const SourceHomePage({
    super.key,
    required this.onOpenSources,
    this.showHeader = true,
  });

  final VoidCallback onOpenSources;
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
              '无需登录注册。导入或新建自己的书源，即可搜索与阅读任意支持的小说站点。',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
            const SizedBox(height: 20),
            FeatureEntry(
              key: const ValueKey('source-manager'),
              title: '书源管理',
              subtitle: '导入、新建、编辑自定义书源',
              icon: CupertinoIcons.square_stack,
              onTap: onOpenSources,
            ),
          ],
        ),
      ),
    ),
  );
}