import 'package:coursaty/src/core/network_structure/data_source/service_interface.dart';
import 'package:coursaty/src/core/network_structure/params/params.dart';
import 'package:dio/dio.dart';

class SiteLinksApiService extends ServicesInterface {
  SiteLinksApiService._();
  static final instance = SiteLinksApiService._();

  @override
  Future<Response> applyService({Params? params}) =>
      super.call(uRLPublicLinks, type: CrudType.get, params: params);
}
