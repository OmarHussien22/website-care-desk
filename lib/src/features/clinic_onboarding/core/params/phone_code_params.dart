import 'package:coursaty/src/core/network_structure/params/params.dart';

class PhoneCodeParams extends Params {
  PhoneCodeParams({required this.ownerPhone});

  final String ownerPhone;

  @override
  Map<String, dynamic> toJson() => {'owner_phone': ownerPhone};
}
