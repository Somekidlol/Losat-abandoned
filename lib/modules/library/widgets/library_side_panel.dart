import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losat/models/manga.dart';
import 'package:losat/modules/library/providers/isar_providers.dart';
import 'package:losat/modules/library/providers/library_state_provider.dart';
import 'package:losat/modules/main_view/nav_groups.dart';
import 'package:losat/modules/main_view/widgets/nav_group_switcher.dart';
import 'package:losat/modules/more/categories/providers/isar_providers.dart';
import 'package:losat/providers/l10n_providers.dart';
import 'package:losat/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Losat's library panel: the column between the navigation rail and the
/// library on a wide window. It holds what used to sit above the grid, the
/// Manga / Anime / Novel switch and the category tabs, as a vertical list.
///
/// The library screen still owns the category [TabController]; this only
/// shows the same tabs in the same order and reports a tap back.
class LibrarySidePanel extends ConsumerWidget {
  const LibrarySidePanel({
    super.key,
    required this.itemType,
    required this.selectedIndex,
    required this.onCategorySelected,
  });

  final ItemType itemType;

  /// The index of the library's current category tab.
  final int selectedIndex;
  final ValueChanged<int> onCategorySelected;

  static const double width = 228;

  /// Whether the window is wide enough for the panel. Narrow windows and TVs
  /// keep the switcher and tabs above the grid.
  static bool shownFor(BuildContext context) =>
      !isTv && MediaQuery.sizeOf(context).width >= 900;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.shiori;
    final c = tokens.color;
    final l10n = context.l10n;
    final route = libraryRouteFor(itemType);
    final members = isGroupedNavRoute(ref, route)
        ? visibleGroupMembers(route, ref.watch(visibleNavDestinationsProvider))
        : const <String>[];

    final categories =
        ref.watch(getMangaCategorieStreamProvider(itemType: itemType)).value ??
        const [];
    final all =
        ref
            .watch(
              getAllMangaStreamProvider(categoryId: null, itemType: itemType),
            )
            .value ??
        const <Manga>[];

    // The same tabs, in the same order, as the library screen builds them:
    // "Default" first when any series has no category, then the visible
    // categories by position.
    final visible = categories.where((e) => !(e.hide ?? false)).toList()
      ..sort((a, b) => (a.pos ?? 0).compareTo(b.pos ?? 0));
    final uncategorised = all
        .where((m) => m.categories == null || m.categories!.isEmpty)
        .length;
    final rows = <(String, int)>[
      if (uncategorised > 0) (l10n.default0, uncategorised),
      for (final category in visible)
        (
          category.name ?? '',
          all
              .where((m) => m.categories?.contains(category.id) ?? false)
              .length,
        ),
    ];

    // Sorting needs the settings row the library reads its sort from.
    final settings = ref.watch(getSettingsStreamProvider).value;
    final sort = settings == null
        ? null
        : ref.watch(
            sortLibraryMangaStateProvider(
              itemType: itemType,
              settings: settings,
            ),
          );
    final anime = itemType == ItemType.anime;
    // The library's sort orders by their stored index, most used first.
    final sorts = <(int, String)>[
      (1, anime ? l10n.last_watched : l10n.last_read),
      (3, anime ? l10n.unwatched_count : l10n.unread_count),
      (6, l10n.date_added),
      (0, l10n.alphabetically),
      (5, anime ? l10n.latest_episode : l10n.latest_chapter),
      (4, anime ? l10n.total_episodes : l10n.total_chapters),
      (2, l10n.last_update_check),
    ];

    String memberLabel(String r) => switch (r) {
      '/MangaLibrary' => l10n.manga,
      '/AnimeLibrary' => l10n.anime,
      _ => l10n.novel,
    };

    return Material(
      color: c.ink1,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: c.hairline)),
        ),
        child: SafeArea(
          right: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 22, 12, 16),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  l10n.library,
                  style: tokens.text.screenTitle.copyWith(
                    color: c.fg,
                    fontSize: 20,
                  ),
                ),
              ),
              if (members.length >= 2) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: c.ink2,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      for (final r in members)
                        Expanded(
                          child: _Segment(
                            label: memberLabel(r),
                            selected: r == route,
                            onTap: () => context.go(r),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              ...[
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                  child: Text(
                    l10n.categories.toUpperCase(),
                    style: tokens.text.overline.copyWith(color: c.fgMuted),
                  ),
                ),
                // One tab is no choice, and the library shows it without tabs:
                // then a single "All" row stands for the whole library.
                if (rows.length < 2)
                  _CategoryRow(
                    name: 'All',
                    count: all.length,
                    selected: true,
                    onTap: () {},
                  )
                else
                  for (var i = 0; i < rows.length; i++)
                    _CategoryRow(
                      name: rows[i].$1,
                      count: rows[i].$2,
                      selected: i == selectedIndex,
                      onTap: () => onCategorySelected(i),
                    ),
                _PanelLink(
                  icon: Symbols.edit_rounded,
                  label: l10n.edit_categories,
                  onTap: () => context.push(
                    '/categories',
                    extra: (
                      true,
                      switch (itemType) {
                        ItemType.manga => 0,
                        ItemType.anime => 1,
                        ItemType.novel => 2,
                      },
                    ),
                  ),
                ),
              ],
              if (settings != null && sort != null) ...[
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                  child: Text(
                    l10n.sort.toUpperCase(),
                    style: tokens.text.overline.copyWith(color: c.fgMuted),
                  ),
                ),
                for (final (index, label) in sorts)
                  _SortRow(
                    name: label,
                    selected: (sort.index ?? 0) == index,
                    reverse: sort.reverse ?? false,
                    // Picking the current order again flips its direction,
                    // as it does in the library's own sort sheet.
                    onTap: () => ref
                        .read(
                          sortLibraryMangaStateProvider(
                            itemType: itemType,
                            settings: settings,
                          ).notifier,
                        )
                        .set(index),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.shiori.color;
    final radius = BorderRadius.circular(7);
    return Material(
      color: selected ? c.accent : Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: selected ? null : onTap,
        child: SizedBox(
          height: 36,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? c.onAccent : c.fgMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.name,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final radius = BorderRadius.circular(8);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: selected ? c.ink3 : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: SizedBox(
              height: 40,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: selected ? c.fg : c.fgMuted,
                      ),
                    ),
                  ),
                  Text(
                    '$count',
                    style: tokens.text.meta.copyWith(color: c.fgMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SortRow extends StatelessWidget {
  const _SortRow({
    required this.name,
    required this.selected,
    required this.reverse,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final bool reverse;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.shiori.color;
    final radius = BorderRadius.circular(8);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: SizedBox(
              height: 40,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: selected ? c.fg : c.fgMuted,
                      ),
                    ),
                  ),
                  if (selected)
                    Icon(
                      reverse
                          ? Symbols.arrow_downward_rounded
                          : Symbols.arrow_upward_rounded,
                      size: 16,
                      color: c.accentInk,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A quiet action at the end of a panel section, such as "Edit categories".
class _PanelLink extends StatelessWidget {
  const _PanelLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.shiori.color;
    final radius = BorderRadius.circular(8);
    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: SizedBox(
            height: 40,
            child: Row(
              children: [
                Icon(icon, size: 16, color: c.fgMuted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: c.fgMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
