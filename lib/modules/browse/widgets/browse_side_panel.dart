import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:losat/models/manga.dart';
import 'package:losat/models/source.dart';
import 'package:losat/modules/browse/browse_screen.dart';
import 'package:losat/modules/browse/sources/widgets/source_list_tile.dart';
import 'package:losat/providers/l10n_providers.dart';
import 'package:losat/repositories/source_repository.dart';
import 'package:losat/utils/item_type_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Losat's Browse panel: the column between the navigation rail and Browse
/// on a wide window. It picks the media, then Sources or Extensions, and
/// under Sources lists the sources themselves; the one picked is shown
/// beside it, so looking inside a source never leaves Browse.
class BrowseSidePanel extends ConsumerWidget {
  const BrowseSidePanel({
    super.key,
    required this.types,
    required this.type,
    required this.kind,
    required this.sources,
    required this.selected,
    required this.onType,
    required this.onKind,
    required this.onSource,
  });

  /// The media on offer, in the order of their tabs.
  final List<ItemType> types;
  final ItemType type;
  final BrowseTabKind kind;

  /// The installed sources of [type], already filtered for display.
  final List<Source> sources;

  /// The source shown beside the panel, if any.
  final Source? selected;
  final ValueChanged<ItemType> onType;
  final ValueChanged<BrowseTabKind> onKind;
  final ValueChanged<Source> onSource;

  static const double width = 228;

  /// A source that stands for the files on this device.
  static bool isLocal(Source source) =>
      source.name == 'local' && source.lang == '';

  /// Whether [a] and [b] are the same source.
  static bool same(Source? a, Source? b) {
    if (a == null || b == null) return false;
    if (isLocal(a) || isLocal(b)) return isLocal(a) && isLocal(b);
    return a.id == b.id;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.shiori;
    final c = tokens.color;
    final l10n = context.l10n;
    final updates =
        ref.watch(extensionUpdateCountProvider(type)).asData?.value ?? 0;

    int byName(Source a, Source b) => (a.name ?? '').compareTo(b.name ?? '');
    final pinned = sources.where((s) => s.isPinned ?? false).toList()
      ..sort(byName);
    final others = sources.where((s) => !(s.isPinned ?? false)).toList()
      ..sort(byName);
    final local = Source(name: 'local', lang: '', itemType: type);

    Widget label(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
      child: Text(
        text.toUpperCase(),
        style: tokens.text.overline.copyWith(color: c.fgMuted),
      ),
    );

    Widget row(Source source) => _SourceRow(
      source: source,
      selected: same(source, selected),
      onTap: () {
        if (!isLocal(source)) {
          sourceRepository.markLastUsed(type, source.id);
        }
        onSource(source);
      },
    );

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
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
            children: [
              Row(
                children: [
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.browse,
                      style: tokens.text.screenTitle.copyWith(
                        color: c.fg,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  if (kind == BrowseTabKind.sources) ...[
                    IconButton(
                      tooltip: l10n.global_search,
                      visualDensity: VisualDensity.compact,
                      onPressed: () =>
                          context.push('/globalSearch', extra: (null, type)),
                      icon: Icon(
                        Symbols.travel_explore_rounded,
                        size: 20,
                        color: c.fgMuted,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.filter,
                      visualDensity: VisualDensity.compact,
                      onPressed: () =>
                          context.push('/sourceFilter', extra: type),
                      icon: Icon(
                        Symbols.filter_list_rounded,
                        size: 20,
                        color: c.fgMuted,
                      ),
                    ),
                  ],
                ],
              ),
              if (types.length >= 2) ...[
                const SizedBox(height: 10),
                _Segments(
                  children: [
                    for (final t in types)
                      _Segment(
                        label: t.localized(l10n),
                        selected: t == type,
                        onTap: () => onType(t),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              _Segments(
                children: [
                  _Segment(
                    label: l10n.sources,
                    selected: kind == BrowseTabKind.sources,
                    onTap: () => onKind(BrowseTabKind.sources),
                  ),
                  _Segment(
                    label: l10n.extensions,
                    badge: updates,
                    selected: kind == BrowseTabKind.extensions,
                    onTap: () => onKind(BrowseTabKind.extensions),
                  ),
                ],
              ),
              if (kind == BrowseTabKind.sources) ...[
                if (pinned.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  label(l10n.pinned),
                  for (final source in pinned) row(source),
                ],
                if (others.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  label(l10n.sources),
                  for (final source in others) row(source),
                ],
                const SizedBox(height: 22),
                label(l10n.other),
                row(local),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Segments extends StatelessWidget {
  const _Segments({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.shiori.color.ink2,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [for (final child in children) Expanded(child: child)],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// A count shown after the label, such as extensions with an update.
  final int badge;

  @override
  Widget build(BuildContext context) {
    final c = context.shiori.color;
    final radius = BorderRadius.circular(7);
    final color = selected ? c.onAccent : c.fgMuted;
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
              badge > 0 ? '$label · $badge' : label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.source,
    required this.selected,
    required this.onTap,
  });

  final Source source;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final l10n = context.l10n;
    final local = BrowseSidePanel.isLocal(source);
    final pinned = source.isPinned ?? false;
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
            padding: const EdgeInsets.only(left: 8),
            child: SizedBox(
              height: 48,
              child: Row(
                children: [
                  SourceIcon(iconUrl: source.iconUrl, size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      local ? l10n.local_source : (source.name ?? ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: selected ? c.fg : c.fgMuted,
                      ),
                    ),
                  ),
                  if (!local) ...[
                    Text(
                      (source.lang ?? '').toUpperCase(),
                      style: tokens.text.meta.copyWith(color: c.fgMuted),
                    ),
                    IconButton(
                      tooltip: l10n.pin,
                      visualDensity: VisualDensity.compact,
                      onPressed: () => sourceRepository.save(
                        source..isPinned = !pinned,
                      ),
                      icon: Icon(
                        Symbols.push_pin_rounded,
                        size: 16,
                        fill: pinned ? 1 : 0,
                        color: pinned ? c.accentInk : c.fgMuted,
                      ),
                    ),
                  ] else
                    const SizedBox(width: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
