import 'package:losat/eval/lib.dart';
import 'package:losat/models/source.dart';
import 'package:losat/services/source_code_errors.dart';

/// The source's search filters, or none when its code will not run (empty,
/// broken, half installed): the screens that ask, a source's home among
/// them, then open and say why it gives nothing, rather than failing to
/// build.
List<dynamic> getFilterList({required Source source}) {
  try {
    final filters = getCachedExtensionService(
      source,
      "",
    ).getFilterList().filters;
    SourceCodeErrors.clear(source.id);
    return filters;
  } catch (e, stack) {
    SourceCodeErrors.report(source, 'Filters', e, stack);
    return [];
  }
}
