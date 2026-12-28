import 'package:coursaty/src/core/network_structure/data_source/service_interface.dart';
import 'package:coursaty/src/core/network_structure/params/params.dart';
import 'package:dio/dio.dart';

class PhoneCodeApiService extends ServicesInterface {
  PhoneCodeApiService._();
  static final instance = PhoneCodeApiService._();

  @override
  Future<Response> applyService({Params? params}) => super.call(
    uRLPublicPhoneCode,
    type: CrudType.post,
    params: params,
    contentType: HeaderContentType.json,
  );
}
