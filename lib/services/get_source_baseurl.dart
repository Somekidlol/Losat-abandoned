import 'package:losat/eval/lib.dart';
import 'package:losat/models/source.dart';
import 'package:losat/services/source_code_errors.dart';
import 'package:losat/providers/browse_state_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'get_source_baseurl.g.dart';

@riverpod
String sourceBaseUrl(Ref ref, {required Source source}) {
  // The one the source declares, when its code will not run to say.
  try {
    return getCachedExtensionService(
      source,
      ref.read(androidProxyServerStateProvider),
    ).sourceBaseUrl;
  } catch (e, stack) {
    SourceCodeErrors.report(source, 'Base URL', e, stack);
    return source.baseUrl ?? '';
  }
}
