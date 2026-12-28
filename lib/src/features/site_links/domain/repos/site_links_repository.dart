import 'package:coursaty/src/core/network_structure/data_source/service_interface.dart';
import 'package:coursaty/src/core/network_structure/repository/repo_interface.dart';
import '../../data/data_sources/site_links_api_service.dart';
import '../../data/models/site_links_model.dart';
import '../entities/site_links_entity.dart';

class SiteLinksRepository extends RepoInterface<SiteLinksEntity> {
  SiteLinksRepository._();
  static final instance = SiteLinksRepository._();

  @override
  ServicesInterface get serviceInstance => SiteLinksApiService.instance;

  @override
  SiteLinksEntity Function(dynamic data) get onParse => SiteLinksModel.fromJson;

  @override
  SiteLinksEntity get testData => const SiteLinksEntity();
}
