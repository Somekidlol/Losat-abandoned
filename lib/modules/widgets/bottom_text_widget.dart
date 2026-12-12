import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

class BottomTextWidget extends StatelessWidget {
  final bool isLoading;
  final String text;
  final bool isComfortableGrid;
  final double? fontSize;
  final int? maxLines;
  final Color? textColor;
  final bool? isTorrent;

  /// A muted line under the title. Only drawn under the cover (the
  /// comfortable grid), where there is room for it.
  final String? subtitle;
  const BottomTextWidget({
    super.key,
    required this.text,
    this.isLoading = false,
    this.isComfortableGrid = false,
    this.fontSize = 12.0,
    this.maxLines = 2,
    this.textColor,
    this.isTorrent = false,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final lines = isTorrent! ? 8 : maxLines;
    if (isComfortableGrid) {
      // Under the cover, on the page's own ground.
      return Padding(
        padding: const EdgeInsetsDirectional.only(
          start: ShioriSpace.s4,
          bottom: ShioriSpace.s4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: tokens.text.card.copyWith(
                fontSize: fontSize,
                color: textColor ?? tokens.color.fg,
              ),
              maxLines: lines,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.start,
            ),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  subtitle!,
                  style: tokens.text.meta.copyWith(
                    color: tokens.color.fgMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      );
    }
    // Over the cover: the image is the ground, so the text is white on a
    // scrim, whatever the theme.
    final label = Padding(
      padding: const EdgeInsetsDirectional.only(
        start: ShioriSpace.s4,
        end: ShioriSpace.s4,
        bottom: ShioriSpace.s4,
      ),
      child: Text(
        text,
        style: tokens.text.card.copyWith(
          color: textColor ?? Colors.white,
          shadows: const [Shadow(color: ShioriScrim.shadow, blurRadius: 3)],
        ),
        maxLines: lines,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.start,
      ),
    );
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: isLoading
          ? label
          : Container(
              height: isTorrent! ? 200 : 70,
              alignment: AlignmentDirectional.bottomStart,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, ShioriScrim.underText],
                ),
              ),
              child: label,
            ),
    );
  }
}
