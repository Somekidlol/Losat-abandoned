import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losat/models/chapter.dart';
import 'package:losat/models/history.dart';
import 'package:losat/models/manga.dart';
import 'package:losat/modules/history/providers/isar_providers.dart';
import 'package:losat/modules/library/widgets/library_entry_utils.dart';
import 'package:losat/modules/library/widgets/library_side_panel.dart';
import 'package:losat/providers/l10n_providers.dart';
import 'package:losat/repositories/chapter_repository.dart';
import 'package:losat/repositories/manga_repository.dart';
import 'package:losat/repositories/settings_repository.dart';
import 'package:losat/utils/extensions/chapter_extensions.dart';
import 'package:shiori/shiori.dart';

/// Whether libraries open on the "Continue" row.
class ContinueShelfState extends Notifier<bool> {
  @override
  bool build() => settingsRepository.current.showContinueShelf ?? true;

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.showContinueShelf = value);
  }
}

final continueShelfProvider = NotifierProvider<ContinueShelfState, bool>(
  ContinueShelfState.new,
);

/// A series to pick up again: where the reader stopped, and how far through
/// the series that is.
class ContinueEntry {
  const ContinueEntry({
    required this.manga,
    required this.chapter,
    required this.progress,
  });

  final Manga manga;
  final Chapter chapter;

  /// Read chapters over all chapters, 0 to 1.
  final double progress;
}

/// The series to offer under "Continue": the most recently read first, each
/// once, only those still in the library, at most [limit].
///
/// [chapterById] and [mangaById] are resolved in one batch by the caller,
/// so building the shelf costs two reads rather than two per row.
List<ContinueEntry> continueEntries(
  List<History> history, {
  required Map<int, Chapter> chapterById,
  required Map<int, Manga> mangaById,
  int limit = 12,
}) {
  int when(History h) => int.tryParse(h.date ?? '') ?? 0;
  final sorted = [...history]..sort((a, b) => when(b).compareTo(when(a)));
  final seen = <int>{};
  final out = <ContinueEntry>[];
  for (final h in sorted) {
    final chapter = chapterById[h.chapterId];
    final manga = mangaById[chapter?.mangaId ?? h.mangaId];
    if (chapter == null || manga == null || manga.id == null) continue;
    if (!(manga.favorite ?? false) || !seen.add(manga.id!)) continue;
    final chapters = manga.chapters.toList();
    final read = chapters.where((c) => c.isRead ?? false).length;
    out.add(
      ContinueEntry(
        manga: manga,
        chapter: chapter,
        progress: chapters.isEmpty ? 0 : read / chapters.length,
      ),
    );
    if (out.length == limit) break;
  }
  return out;
}

/// "Continue" at the top of a library: the series in progress for this
/// media, one tap from the reader. Renders nothing when there is none.
class ContinueShelf extends ConsumerWidget {
  const ContinueShelf({super.key, required this.itemType});

  final ItemType itemType;

  static const double _coverWidth = 96;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(continueShelfProvider)) return const SizedBox.shrink();
    final history = ref.watch(getAllHistoryStreamProvider(itemType: itemType));
    final entries = history.whenOrNull(
      data: (rows) {
        final chapterIds = rows.map((h) => h.chapterId).nonNulls.toList();
        final chapterById = {
          for (final c in chapterRepository.getAllByIds(chapterIds).nonNulls)
            c.id!: c,
        };
        final mangaIds = chapterById.values
            .map((c) => c.mangaId)
            .nonNulls
            .toSet()
            .toList();
        final mangaById = {
          for (final m in mangaRepository.getAllByIds(mangaIds).nonNulls)
            m.id!: m,
        };
        return continueEntries(
          rows,
          chapterById: chapterById,
          mangaById: mangaById,
        );
      },
    );
    if (entries == null || entries.isEmpty) return const SizedBox.shrink();

    // Losat: on a wide window the row of covers gives way to one banner for
    // the series read last.
    if (LibrarySidePanel.shownFor(context)) {
      return _JumpBackIn(entry: entries.first, itemType: itemType);
    }

    final tokens = context.shiori;
    final text = tokens.text;
    // A cover, then two lines of title and one of chapter under it,
    // measured in the fonts and text size they are drawn in: an estimate
    // from the font sizes alone fell a few pixels short of a two-line title.
    // Each style is merged into the ambient one, as Text does, so the
    // measure uses the theme's font family and not the default one.
    final scaler = MediaQuery.textScalerOf(context);
    final ambient = DefaultTextStyle.of(context).style;
    double linesOf(TextStyle style, int count) {
      final painter = TextPainter(
        text: TextSpan(
          text: List.filled(count, 'Hg').join('\n'),
          style: ambient.merge(style),
        ),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    final tileHeight =
        _coverWidth / coverAspect +
        ShioriSpace.s4 +
        linesOf(text.card, 2) +
        linesOf(text.meta, 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShioriSectionHeader(
          title: context.l10n.continue_reading,
          overline: true,
        ),
        SizedBox(
          height: tileHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(width: ShioriSpace.s12),
            itemBuilder: (context, i) {
              final e = entries[i];
              return SizedBox(
                width: _coverWidth,
                child: ShioriCoverTile(
                  subtitle: e.chapter.name,
                  cover: ShioriCover(
                    image: resolveCoverImage(e.manga, ref),
                    title: e.manga.name ?? '',
                    progress: e.progress,
                    onTap: () => e.chapter.pushToReaderView(context),
                    onLongPress: () =>
                        context.push('/manga-reader/detail', extra: e.manga.id),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: ShioriSpace.s8),
      ],
    );
  }
}

/// Losat's "Jump back in" banner: the series read last, its cover, where the
/// reader stopped, and a button straight back to that chapter.
class _JumpBackIn extends ConsumerWidget {
  const _JumpBackIn({required this.entry, required this.itemType});

  final ContinueEntry entry;
  final ItemType itemType;

  static const double _coverWidth = 96;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.shiori;
    final c = tokens.color;
    final l10n = context.l10n;
    final e = entry;
    void resume() => e.chapter.pushToReaderView(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        ShioriSpace.s8,
        ShioriSpace.s16,
        ShioriSpace.s16,
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Color.alphaBlend(c.accent.withValues(alpha: 0.10), c.ink0),
          border: Border.all(color: c.accent.withValues(alpha: 0.32)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            SizedBox(
              width: _coverWidth,
              height: _coverWidth / coverAspect,
              child: ShioriCover(
                image: resolveCoverImage(e.manga, ref),
                title: e.manga.name ?? '',
                progress: e.progress,
                onTap: resume,
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'JUMP BACK IN',
                    style: tokens.text.overline.copyWith(color: c.accentInk),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    e.manga.name ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.text.screenTitle.copyWith(
                      color: c.fg,
                      fontSize: 34,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    e.chapter.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.text.body.copyWith(color: c.fgMuted),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ShioriButton(label: l10n.resume, onPressed: resume),
                      const SizedBox(width: 10),
                      ShioriButton.secondary(
                        label: itemType == ItemType.anime
                            ? l10n.episodes
                            : l10n.chapters,
                        onPressed: () => context.push(
                          '/manga-reader/detail',
                          extra: e.manga.id,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
