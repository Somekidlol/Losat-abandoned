import 'dart:ui' show Color;
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:losat/providers/theme_mode_state_provider.dart';
import 'package:losat/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'flex_scheme_color_state_provider.g.dart';

/// Provides both the selected theme index and the resolved FlexSchemeColor.
///
/// Returns a tuple `(color, index)`:
/// - `color` -> the resolved FlexSchemeColor (light or dark variant),
///              depending on the current theme mode
/// - `index` -> the selected FlexSchemeColor index stored in Isar
@riverpod
class FlexSchemeColorState extends _$FlexSchemeColorState {
  @override
  (FlexSchemeColor color, int index) build() {
    final index = settingsRepository.current.flexSchemeColorIndex!;
    final color = ref.read(themeModeStateProvider)
        ? ThemeAA.schemes[index].dark
        : ThemeAA.schemes[index].light;
    return (color, index);
  }

  void setTheme(FlexSchemeColor color, int index) {
    state = (color, index);
    settingsRepository.update((s) => s.flexSchemeColorIndex = index);
  }
}

class ThemeAA {
  /// Losat's own red-on-black palette. It sits first so it is index 0, the
  /// default for a new install; the stock palettes follow it.
  static const FlexSchemeData losat = FlexSchemeData(
    name: 'Losat',
    description: 'Red and black',
    light: FlexSchemeColor(
      primary: Color(0xFFC1121F),
      primaryContainer: Color(0xFFFFDAD6),
      secondary: Color(0xFF5F5E62),
      secondaryContainer: Color(0xFFE5E1E6),
      tertiary: Color(0xFF8C1D18),
      tertiaryContainer: Color(0xFFFFDAD6),
      appBarColor: Color(0xFFE5E1E6),
      error: Color(0xFFBA1A1A),
    ),
    dark: FlexSchemeColor(
      primary: Color(0xFFE11D2E),
      primaryContainer: Color(0xFF4A0F18),
      secondary: Color(0xFFC9C9D1),
      secondaryContainer: Color(0xFF26262B),
      tertiary: Color(0xFFF2A3AA),
      tertiaryContainer: Color(0xFF3A0D13),
      appBarColor: Color(0xFF26262B),
      error: Color(0xFFFFB4AB),
    ),
  );

  static const List<FlexSchemeData> schemes = <FlexSchemeData>[
    losat,
    ...FlexColor.schemesList,
  ];
}
