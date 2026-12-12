import 'package:losat/eval/lib.dart';
import 'package:losat/models/source.dart';
import 'package:losat/services/source_code_errors.dart';
import 'package:losat/providers/browse_state_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'supports_latest.g.dart';

@riverpod
bool supportsLatest(Ref ref, {required Source source}) {
  final androidProxy = ref.read(androidProxyServerStateProvider);
  // Code that will not run has no Latest to offer; the source's home still
  // opens, rather than showing an error where its tabs go.
  try {
    return getCachedExtensionService(source, androidProxy).supportsLatest;
  } catch (e, stack) {
    SourceCodeErrors.report(source, 'Latest', e, stack);
    return false;
  }
}
