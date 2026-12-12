import 'package:losat/eval/lib.dart';
import 'package:losat/eval/model/source_preference.dart';
import 'package:losat/models/source.dart';
import 'package:losat/services/source_code_errors.dart';

/// The source's own settings, or none when its code will not run.
List<SourcePreference> getSourcePreference({required Source source}) {
  try {
    return getCachedExtensionService(source, "").getSourcePreferences();
  } catch (e, stack) {
    SourceCodeErrors.report(source, 'Settings', e, stack);
    return [];
  }
}
