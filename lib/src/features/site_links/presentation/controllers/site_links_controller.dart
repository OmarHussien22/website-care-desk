import 'package:coursaty/src/core/network_structure/resources/data_state/data_state.dart';
import 'package:get/get.dart';
import '../../domain/entities/site_links_entity.dart';
import '../../domain/use_cases/fetch_site_links_use_case.dart';

/// Until the links arrive, or if they never do, the page shows none.
class SiteLinksController extends GetxController {
  SiteLinksEntity links = const SiteLinksEntity();

  @override
  void onInit() {
    super.onInit();
    fetchLinks();
  }

  Future<void> fetchLinks() async {
    final state = await FetchSiteLinksUseCase()();
    if (isClosed || state is! DataSuccess<SiteLinksEntity>) return;
    links = state.data ?? const SiteLinksEntity();
    update();
  }
}
