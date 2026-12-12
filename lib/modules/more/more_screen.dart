import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losat/providers/reader_state_provider.dart';
import 'package:losat/modules/more/widgets/downloaded_only_widget.dart';
import 'package:losat/modules/more/widgets/incognito_mode_widget.dart';
import 'package:losat/modules/more/widgets/list_tile_widget.dart';
import 'package:losat/providers/l10n_providers.dart';
import 'package:losat/utils/platform_utils.dart';
import 'package:losat/models/manga.dart';
import 'package:losat/modules/main_view/providers/tv_mode_provider.dart';
import 'package:losat/repositories/chapter_repository.dart';
import 'package:losat/repositories/history_repository.dart';
import 'package:losat/repositories/manga_repository.dart';
import 'package:losat/utils/item_type_filters.dart';
import 'package:losat/router/router.dart';
import 'package:losat/modules/calendar/calendar_screen.dart';
import 'package:losat/modules/library/widgets/library_side_panel.dart';
import 'package:losat/modules/more/about/about_screen.dart';
import 'package:losat/modules/more/categories/categories_screen.dart';
import 'package:losat/modules/more/data_and_storage/data_and_storage.dart';
import 'package:losat/modules/more/download_queue/download_queue_screen.dart';
import 'package:losat/modules/more/settings/appearance/appearance_screen.dart';
import 'package:losat/modules/more/settings/browse/browse_screen.dart';
import 'package:losat/modules/more/settings/downloads/downloads_screen.dart';
import 'package:losat/modules/more/settings/general/general_screen.dart';
import 'package:losat/modules/more/settings/keyboard_shortcuts/keyboard_shortcuts_screen.dart';
import 'package:losat/modules/more/settings/player/player_overview_screen.dart';
import 'package:losat/modules/more/settings/reader/novel_reader_screen.dart';
import 'package:losat/modules/more/settings/reader/reader_screen.dart';
import 'package:losat/modules/more/settings/security/security_screen.dart';
import 'package:losat/modules/more/settings/settings_search.dart';
import 'package:losat/modules/more/settings/sync/sync.dart';
import 'package:losat/modules/more/settings/track/track.dart';
import 'package:losat/modules/more/statistics/statistics_screen.dart';
import 'package:losat/modules/widgets/losat_side_panel.dart';

class MoreScreen extends ConsumerStatefulWidget {
  const MoreScreen({super.key});

  @override
  ConsumerState<MoreScreen> createState() => MoreScreenState();
}

class MoreScreenState extends ConsumerState<MoreScreen> {
  /// Losat, wide window: the section open beside the panel.
  String _section = 'overview';

  /// Losat, wide window: More and Settings as one screen. The panel lists
  /// every section; the one picked is shown beside it, so nothing here
  /// opens as a page of its own.
  Widget _buildWide(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    final hiddenItems = ref.watch(hideItemsStateProvider);
    final animeOnly = ref.watch(animeOnlyTvModeProvider);

    // Each section: its key, label, icon and the screen it shows.
    final library = <(String, String, IconData, Widget)>[
      (
        'downloadQueue',
        l10n.download_queue,
        Symbols.download_rounded,
        const DownloadQueueScreen(),
      ),
      (
        'categories',
        l10n.categories,
        Symbols.label_rounded,
        const CategoriesScreen(data: (false, 0)),
      ),
      (
        'statistics',
        l10n.statistics,
        Symbols.query_stats_rounded,
        const StatisticsScreen(),
      ),
      (
        'calendar',
        l10n.calendar,
        Symbols.calendar_month_rounded,
        const CalendarScreen(),
      ),
    ];
    final settings = <(String, String, IconData, Widget)>[
      ('general', l10n.general, Symbols.tune_rounded, const GeneralScreen()),
      (
        'appearance',
        l10n.appearance,
        Symbols.palette_rounded,
        const AppearanceScreen(),
      ),
      if (!animeOnly && !hiddenItems.contains('/MangaLibrary'))
        (
          'reader',
          l10n.reader,
          Symbols.chrome_reader_mode_rounded,
          const ReaderScreen(),
        ),
      if (!animeOnly && !hiddenItems.contains('/NovelLibrary'))
        (
          'novelReader',
          l10n.novel_reader,
          Symbols.menu_book_rounded,
          const NovelReaderScreen(),
        ),
      if (!hiddenItems.contains('/AnimeLibrary'))
        (
          'player',
          l10n.player,
          Symbols.play_circle_rounded,
          const PlayerOverviewScreen(),
        ),
      (
        'keyboardShortcuts',
        l10n.keyboard_shortcuts,
        Symbols.keyboard_rounded,
        const KeyboardShortcutsScreen(),
      ),
      (
        'downloads',
        l10n.downloads,
        Symbols.download_rounded,
        const DownloadsScreen(),
      ),
      ('browse', l10n.browse, Symbols.explore_rounded, const BrowseSScreen()),
      ('track', l10n.tracking, Symbols.sync_rounded, const TrackScreen()),
      ('sync', l10n.syncing, Symbols.cloud_sync_rounded, const SyncScreen()),
      (
        'security',
        l10n.security,
        Symbols.security_rounded,
        const SecurityScreen(),
      ),
    ];
    final app = <(String, String, IconData, Widget)>[
      (
        'dataAndStorage',
        l10n.data_and_storage,
        Symbols.storage_rounded,
        const DataAndStorage(),
      ),
      ('about', l10n.about, Symbols.info_rounded, const AboutScreen()),
    ];

    Widget? picked;
    for (final (key, _, _, screen) in [...library, ...settings, ...app]) {
      if (key == _section) picked = screen;
    }
    // Failing a section, the overview: the reading numbers and the two modes.
    final Widget content =
        picked ??
        Scaffold(
      body: SingleChildScrollView(
        padding: pageInsets(context),
        child: Column(
          children: [
            const SizedBox(height: ShioriSpace.s16),
            const _ReadingSummary(),
            ShioriSettingsGroup(
              title: l10n.group_modes,
              children: const [DownloadedOnlyWidget(), IncognitoModeWidget()],
            ),
          ],
        ),
      ),
    );

    List<Widget> rows(List<(String, String, IconData, Widget)> sections) => [
      for (final (key, label, icon, _) in sections)
        LosatPanelRow(
          label: label,
          icon: icon,
          selected: _section == key,
          onTap: () => setState(() => _section = key),
        ),
    ];

    return Row(
      children: [
        LosatSidePanel(
          title: l10n.more,
          children: [
            const SizedBox(height: 14),
            LosatPanelRow(
              label: l10n.search_settings,
              icon: Symbols.search_rounded,
              onTap: () => showSearch(
                context: context,
                delegate: SettingsSearchDelegate(l10n),
              ),
            ),
            LosatPanelRow(
              label: 'Overview',
              icon: Symbols.dashboard_rounded,
              selected: _section == 'overview',
              onTap: () => setState(() => _section = 'overview'),
            ),
            LosatPanelLabel(l10n.library),
            ...rows(library),
            LosatPanelLabel(l10n.settings),
            ...rows(settings),
            LosatPanelLabel(l10n.group_app),
            ...rows(app),
          ],
        ),
        // Keyed by section, so each starts fresh when it is picked.
        Expanded(
          child: KeyedSubtree(key: ValueKey(_section), child: content),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    final hiddenItems = ref.watch(hideItemsStateProvider);
    // The tab stays mounted between visits; count again on each return so
    // the numbers include what was read meanwhile.
    ref.listen<String?>(routerCurrentLocationStateProvider, (_, location) {
      if (location == '/more') ref.invalidate(readingSummaryProvider);
    });
    if (LibrarySidePanel.shownFor(context)) return _buildWide(context);
    return Scaffold(
      body: SingleChildScrollView(
        padding: pageInsets(context),
        child: Column(
          children: [
            SizedBox(height: MediaQuery.paddingOf(context).top),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ShioriSpace.s16,
                ShioriSpace.s16,
                ShioriSpace.s16,
                ShioriSpace.s8,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.more,
                  style: context.shiori.text.screenTitle.copyWith(
                    color: context.shiori.color.fg,
                  ),
                ),
              ),
            ),
            const _ReadingSummary(),
            // What the whole app does for now: only what is downloaded, or
            // nothing kept in the history.
            ShioriSettingsGroup(
              title: l10n.group_modes,
              children: const [DownloadedOnlyWidget(), IncognitoModeWidget()],
            ),
            ShioriSettingsGroup(
              title: l10n.library,
              children: [
                if (hiddenItems.contains("/history"))
                  ListTileWidget(
                    onTap: () => context.push('/history'),
                    icon: Symbols.history_rounded,
                    title: l10n.history,
                  ),
                // Downloads are hidden on TV: no offline use case, and the
                // download buttons are hidden there too, so a queue entry
                // would just dangle.
                if (!isTv)
                  ListTileWidget(
                    onTap: () => context.push('/downloadQueue'),
                    icon: Symbols.download_rounded,
                    title: l10n.download_queue,
                  ),
                ListTileWidget(
                  onTap: () => context.push('/categories', extra: (false, 0)),
                  icon: Symbols.label_rounded,
                  title: l10n.categories,
                ),
                ListTileWidget(
                  onTap: () => context.push('/statistics'),
                  icon: Symbols.query_stats_rounded,
                  title: l10n.statistics,
                ),
                ListTileWidget(
                  onTap: () => context.push('/calendarScreen'),
                  icon: Symbols.calendar_month_rounded,
                  title: l10n.calendar,
                ),
                // Mass migration is otherwise only reachable from a series'
                // overflow menu, which the TV detail view lacks. It is a
                // library-wide tool (it lists every source in the library),
                // seeded with anime since the TV build is anime-first; the TV
                // detail's per-source shortcut covers the other libraries.
                if (isTv)
                  ListTileWidget(
                    onTap: () => context.push(
                      '/massMigration',
                      extra: (ItemType.anime, null),
                    ),
                    icon: Symbols.swap_horiz_rounded,
                    title: l10n.mass_migration_title,
                  ),
              ],
            ),
            ShioriSettingsGroup(
              title: l10n.group_app,
              children: [
                ListTileWidget(
                  onTap: () => context.push('/dataAndStorage'),
                  icon: Symbols.storage_rounded,
                  title: l10n.data_and_storage,
                ),
                ListTileWidget(
                  onTap: () => context.push('/settings'),
                  icon: Symbols.settings_rounded,
                  title: l10n.settings,
                ),
                ListTileWidget(
                  onTap: () => context.push('/about'),
                  icon: Symbols.info_rounded,
                  title: l10n.about,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The reader's library in three numbers, across the media they use:
/// series, chapters read, time spent. Counted in the database, never by
/// loading rows; a tap opens the full statistics.
final readingSummaryProvider = FutureProvider.autoDispose<(int, int, int)>((
  ref,
) async {
  final types = ref.watch(animeOnlyTvModeProvider)
      ? const [ItemType.anime]
      : hiddenItemTypes(ref.watch(hideItemsStateProvider));
  var series = 0, read = 0, seconds = 0;
  for (final type in types) {
    series += await mangaRepository.countFavoritesByItemType(type);
    read += await chapterRepository.countReadByFavoriteItemType(type);
    final times = await historyRepository.getReadingTimesByItemType(type);
    seconds += times.fold<int>(0, (sum, v) => sum + (v ?? 0));
  }
  return (series, read, seconds);
});

class _ReadingSummary extends ConsumerWidget {
  const _ReadingSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(readingSummaryProvider).asData?.value;
    if (summary == null) return const SizedBox.shrink();
    final (series, read, seconds) = summary;
    final l10n = context.l10n;
    final tokens = context.shiori;
    final hours = seconds ~/ 3600;
    final stats = [
      ('$series', l10n.series),
      ('$read', l10n.chapters_read),
      (hours > 0 ? '$hours h' : '${seconds ~/ 60} min', l10n.reading_time),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        0,
        ShioriSpace.s16,
        ShioriSpace.s8,
      ),
      child: Row(
        spacing: ShioriSpace.s8,
        children: [
          for (final (value, label) in stats)
            Expanded(
              child: Material(
                color: tokens.color.ink2,
                borderRadius: BorderRadius.circular(ShioriShape.card),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push('/statistics'),
                  child: Padding(
                    padding: const EdgeInsets.all(ShioriSpace.s12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          value,
                          style: tokens.text.seriesTitle.copyWith(
                            color: tokens.color.fg,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tokens.caption,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
