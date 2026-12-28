import 'package:coursaty/src/core/network_structure/params/params.dart';
import 'package:coursaty/src/core/network_structure/resources/data_state/data_state.dart';
import 'package:coursaty/src/super/use_case/user_case.dart';
import '../entities/site_links_entity.dart';
import '../repos/site_links_repository.dart';

class FetchSiteLinksUseCase extends UseCase<SiteLinksEntity, NOParams> {
  @override
  Future<DataState<SiteLinksEntity>>? call({NOParams? params}) =>
      SiteLinksRepository.instance.call(params: params);
}
