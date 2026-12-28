import 'package:coursaty/src/core/network_structure/data_source/service_interface.dart';
import 'package:coursaty/src/core/network_structure/repository/repo_interface.dart';
import '../../data/data_sources/phone_code_api_service.dart';

/// Asks the backend to send the sign-up code. The answer carries no data.
class PhoneCodeRepository extends RepoInterface<bool> {
  PhoneCodeRepository._();
  static final instance = PhoneCodeRepository._();

  @override
  ServicesInterface get serviceInstance => PhoneCodeApiService.instance;

  @override
  ResponseType get responseType => ResponseType.withoutData;

  @override
  bool Function(dynamic data) get onParse =>
      (_) => true;

  @override
  bool get testData => true;
}
