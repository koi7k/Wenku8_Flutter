import 'package:flutter/cupertino.dart';

import 'app_interactions.dart';
import 'app_ui.dart';
import 'app_branding.dart';
import 'bookmark_library_page.dart';
import 'catalog.dart';
import 'feature_pages.dart';
import 'library_state.dart';
import 'offline_repository.dart';
import 'pages.dart' show SettingsPage;
import 'ui_notifiers.dart';
import 'updates/app_updates.dart';
import 'updates/update_page.dart';
import 'sources/source_pages.dart';
import 'sources/source_repository.dart';

class MyPage extends StatelessWidget {
  const MyPage({
    super.key,
    required this.state,
    required this.repository,
    this.showHeader = true,
  });
  final LibraryState state;
  final NovelRepository repository;
  final bool showHeader;

  Widget buildHeader(BuildContext context) => const Align(
    alignment: Alignment.centerLeft,
    child: ArchiveMasthead(title: '我的', code: '04 / PERSONAL ARCHIVE'),
  );

  @override
  Widget build(BuildContext context) {
    return GlassHeaderLayout(
      showHeader: showHeader,
      header: buildHeader(context),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            key: const PageStorageKey('my-page'),
            padding: featurePadding(
              context,
            ).copyWith(bottom: MediaQuery.paddingOf(context).bottom + 120),
            children: [
              if (sourceRepositoryOf(repository) case final sources?) ...[
                AnimatedBuilder(
                  animation: sources.store,
                  builder: (context, _) => FeatureEntry(
                    key: const ValueKey('my-sources'),
                    title: '书源管理',
                    subtitle: sources.store.sources.isEmpty
                        ? '导入或创建自己的书源'
                        : '${sources.store.enabled.length} 个已启用 · ${sources.store.sources.length} 个书源',
                    icon: CupertinoIcons.square_stack,
                    onTap: () => openSourceManager(
                      context,
                      sources,
                      library: state,
                      reduceMotion: state.reduceMotion,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              ActiveListenableBuilder(
                listenable: state.bookmarkChanges,
                builder: (context) {
                  final count = libraryBookmarks(
                    state,
                    books: repository is OfflineNovelRepository
                        ? (repository as OfflineNovelRepository).local
                        : null,
                  ).length;
                  return FeatureEntry(
                    key: const ValueKey('my-bookmarks'),
                    title: '书签',
                    subtitle: count == 0 ? '收藏喜欢的句子与阅读位置' : '$count 条书签与摘录',
                    icon: CupertinoIcons.bookmark,
                    onTap: () => pushNovelPage<void>(
                      context,
                      BookmarkLibraryPage(state: state, repository: repository),
                      reduceMotion: state.reduceMotion,
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              FeatureEntry(
                key: const ValueKey('my-settings'),
                title: '设置',
                subtitle: '阅读、外观、性能与本地数据',
                icon: CupertinoIcons.settings,
                onTap: () => pushNovelPage<void>(
                  context,
                  ArchiveFeaturePage(
                    title: '设置',
                    code: 'SYSTEM / PREFERENCES',
                    child: SettingsPage(
                      state: state,
                      repository: repository,
                      showHeader: false,
                    ),
                  ),
                  reduceMotion: state.reduceMotion,
                ),
              ),
              const SizedBox(height: 14),
              FeatureEntry(
                key: const ValueKey('my-about'),
                title: '关于',
                subtitle: '版本 $currentAppVersion',
                icon: CupertinoIcons.info_circle,
                onTap: () => pushNovelPage<void>(
                  context,
                  ArchiveFeaturePage(
                    title: '关于',
                    code: 'ABOUT',
                    child: ListView(
                      padding: featurePadding(context),
                      children: const [
                        AppText(
                          appName,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 12),
                        AppText(
                          '版本 $currentAppVersion',
                          style: TextStyle(fontSize: 14),
                        ),
                        SizedBox(height: 20),
                        AppText(
                          '本地优先的小说阅读器：支持自定义书源、本地导入与排版预设。全部数据保存在本机，无需登录注册。',
                          style: TextStyle(fontSize: 13, height: 1.7),
                        ),
                      ],
                    ),
                  ),
                  reduceMotion: state.reduceMotion,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
