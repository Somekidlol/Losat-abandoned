import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The column between Losat's navigation rail and a screen on a wide window:
/// a title, then whatever sections the screen gives it.
class LosatSidePanel extends StatelessWidget {
  const LosatSidePanel({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  static const double width = 228;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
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
                  title,
                  style: tokens.text.screenTitle.copyWith(
                    color: c.fg,
                    fontSize: 20,
                  ),
                ),
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// A switch of a few options side by side, the selected one filled red.
class LosatPanelSegments extends StatelessWidget {
  const LosatPanelSegments({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.shiori.color;
    final radius = BorderRadius.circular(7);
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: c.ink2,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: Material(
                  color: i == selectedIndex ? c.accent : Colors.transparent,
                  borderRadius: radius,
                  child: InkWell(
                    borderRadius: radius,
                    onTap: i == selectedIndex ? null : () => onSelected(i),
                    child: SizedBox(
                      height: 36,
                      child: Center(
                        child: Text(
                          labels[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: i == selectedIndex ? c.onAccent : c.fgMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The small capital heading over a panel section.
class LosatPanelLabel extends StatelessWidget {
  const LosatPanelLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 22, 8, 6),
      child: Text(
        text.toUpperCase(),
        style: tokens.text.overline.copyWith(color: tokens.color.fgMuted),
      ),
    );
  }
}

/// One choice or action in a panel section.
class LosatPanelRow extends StatelessWidget {
  const LosatPanelRow({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.icon,
    this.trailing,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;
  final IconData? icon;

  /// A short muted text at the end of the row, such as a count.
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final radius = BorderRadius.circular(8);
    final color = selected ? c.fg : c.fgMuted;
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
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: color),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: color,
                      ),
                    ),
                  ),
                  if (trailing != null)
                    Text(
                      trailing!,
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
