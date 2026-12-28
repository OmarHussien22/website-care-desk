import 'package:coursaty/src/core/network_structure/resources/data_state/data_state.dart';
import 'package:coursaty/src/super/use_case/user_case.dart';
import '../../core/params/phone_code_params.dart';
import '../repos/phone_code_repository.dart';

class RequestPhoneCodeUseCase extends UseCase<bool, PhoneCodeParams> {
  @override
  Future<DataState<bool>>? call({PhoneCodeParams? params}) =>
      PhoneCodeRepository.instance.call(params: params);
}
