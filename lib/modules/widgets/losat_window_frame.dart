import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:window_manager/window_manager.dart';

/// Losat's own title bar on Windows, in place of the system's white one.
///
/// The native bar is hidden at startup (see `main.dart`), so this strip is
/// what the window is dragged by and where minimise, maximise and close
/// live. It steps aside in full screen, where a reader or player takes the
/// whole window.
class LosatWindowFrame extends StatefulWidget {
  const LosatWindowFrame({super.key, required this.child});

  final Widget child;

  static const double barHeight = 32;

  @override
  State<LosatWindowFrame> createState() => _LosatWindowFrameState();
}

class _LosatWindowFrameState extends State<LosatWindowFrame>
    with WindowListener {
  bool _fullScreen = false;
  bool _maximized = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _sync();
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  Future<void> _sync() async {
    final fullScreen = await windowManager.isFullScreen();
    final maximized = await windowManager.isMaximized();
    if (!mounted) return;
    setState(() {
      _fullScreen = fullScreen;
      _maximized = maximized;
    });
  }

  @override
  void onWindowEnterFullScreen() => _sync();

  @override
  void onWindowLeaveFullScreen() => _sync();

  @override
  void onWindowMaximize() => _sync();

  @override
  void onWindowUnmaximize() => _sync();

  @override
  Widget build(BuildContext context) {
    if (_fullScreen) return widget.child;
    final c = context.shiori.color;
    return Column(
      children: [
        Material(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          child: SizedBox(
            height: LosatWindowFrame.barHeight,
            child: Row(
              children: [
                // The empty stretch is the handle: drag to move, double-click
                // to maximise.
                const Expanded(
                  child: DragToMoveArea(child: SizedBox.expand()),
                ),
                _CaptionButton(
                  icon: Symbols.remove_rounded,
                  tooltip: 'Minimize',
                  onPressed: windowManager.minimize,
                ),
                _CaptionButton(
                  icon: _maximized
                      ? Symbols.filter_none_rounded
                      : Symbols.crop_square_rounded,
                  tooltip: _maximized ? 'Restore' : 'Maximize',
                  onPressed: () => _maximized
                      ? windowManager.unmaximize()
                      : windowManager.maximize(),
                ),
                _CaptionButton(
                  icon: Symbols.close_rounded,
                  tooltip: 'Close',
                  hoverColor: c.accent,
                  hoverIconColor: c.onAccent,
                  onPressed: windowManager.close,
                ),
              ],
            ),
          ),
        ),
        Expanded(child: widget.child),
      ],
    );
  }
}

class _CaptionButton extends StatefulWidget {
  const _CaptionButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.hoverColor,
    this.hoverIconColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? hoverColor;
  final Color? hoverIconColor;

  @override
  State<_CaptionButton> createState() => _CaptionButtonState();
}

class _CaptionButtonState extends State<_CaptionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.shiori.color;
    // A Semantics label, not a Tooltip: this strip sits above the app's
    // Navigator, where there is no Overlay for a tooltip to show in.
    return Semantics(
      button: true,
      label: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: Container(
            width: 46,
            height: LosatWindowFrame.barHeight,
            color: _hovered ? (widget.hoverColor ?? c.ink3) : null,
            child: Icon(
              widget.icon,
              size: 16,
              color: _hovered
                  ? (widget.hoverIconColor ?? c.fg)
                  : c.fgMuted,
            ),
          ),
        ),
      ),
    );
  }
}
