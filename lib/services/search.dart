import 'package:losat/eval/model/m_pages.dart';
import 'package:losat/models/source.dart';
import 'package:losat/providers/browse_state_provider.dart';
import 'package:losat/repositories/manga_repository.dart';
import 'package:losat/services/isolate_service.dart';
import 'package:losat/services/local_source_page.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'search.g.dart';

@riverpod
Future<MPages?> search(
  Ref ref, {
  required Source source,
  required String query,
  required int page,
  required List<dynamic> filterList,
}) async {
  if (source.name == "local" && source.lang == "") {
    return localSourcePage(
      (offset, limit) => mangaRepository.searchLocalByItemType(
        source.itemType,
        query,
        offset,
        limit,
      ),
      page,
    );
  }
  return getIsolateService.get<MPages?>(
    query: query,
    filterList: filterList,
    source: source,
    page: page,
    serviceType: 'search',
    proxyServer: ref.read(androidProxyServerStateProvider),
  );
}
