import 'dart:async';

import 'package:coursaty/src/core/app/meddesk_config.dart';
import 'package:coursaty/src/core/network_structure/constants/exception_constants.dart';
import 'package:coursaty/src/core/network_structure/resources/data_state/data_state.dart';
import 'package:coursaty/src/features/clinic_onboarding/core/params/clinic_registration_params.dart';
import 'package:coursaty/src/features/clinic_onboarding/core/params/phone_code_params.dart';
import 'package:coursaty/src/features/clinic_onboarding/core/utils/phone_number_formatter.dart';
import 'package:coursaty/src/features/clinic_onboarding/domain/entities/specialty_entity.dart';
import 'package:coursaty/src/features/clinic_onboarding/domain/use_cases/fetch_specialties_use_case.dart';
import 'package:coursaty/src/features/clinic_onboarding/domain/use_cases/register_clinic_use_case.dart';
import 'package:coursaty/src/features/clinic_onboarding/domain/use_cases/request_phone_code_use_case.dart';
import 'package:coursaty/src/landing/core/navigation/meddesk_actions.dart';
import 'package:coursaty/src/super/controllers/resources/get/get_controller_interface.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ClinicRegistrationController
    extends GetControllerInterface<ClinicRegistrationEntity> {
  ClinicRegistrationController({
    RequestPhoneCodeUseCase? requestPhoneCode,
    RegisterClinicUseCase? registerClinic,
  }) : _requestPhoneCode = requestPhoneCode ?? RequestPhoneCodeUseCase(),
       _registerClinic = registerClinic ?? RegisterClinicUseCase();

  /// The backend accepts one code request a minute for each phone.
  static const resendDelay = 60;

  final RequestPhoneCodeUseCase _requestPhoneCode;
  final RegisterClinicUseCase _registerClinic;

  final GlobalKey<FormState> globalKey = GlobalKey<FormState>();
  late final TextEditingController fullNameController;
  late final TextEditingController countryController;
  late final TextEditingController countryCodeController;
  late final TextEditingController phoneController;
  late final TextEditingController emailController;
  late final TextEditingController passwordController;
  late final TextEditingController confirmPasswordController;
  late final TextEditingController clinicNameController;
  late final TextEditingController codeController;

  DataState<List<SpecialtyEntity>> specialtiesState =
      DataInitial<List<SpecialtyEntity>>();
  SpecialtyEntity? selectedSpecialty;
  String clinicType = 'doctor';
  bool showPassword = false;
  bool integrationUnavailable = false;

  DataState<bool> codeState = DataInitial<bool>();

  /// The phone the last code was sent to; null until a code is sent.
  String? codePhone;
  int resendIn = 0;
  Timer? _resendTimer;

  bool get registrationEndpointAvailable =>
      MedDeskConfig.publicRegistrationPath.isNotEmpty;
  bool get specialtiesEndpointAvailable =>
      MedDeskConfig.publicSpecialtiesPath.isNotEmpty;
  bool get codeSent => codePhone != null;
  bool get isSendingCode => codeState is DataLoading<bool>;
  bool get isSubmitting =>
      isSendingCode || state is DataLoading<ClinicRegistrationEntity>;
  String get _phone => PhoneNumberFormatter.toInternational(
    countryCode: countryCodeController.text,
    localNumber: phoneController.text,
  );

  @override
  void onInit() {
    super.onInit();
    fullNameController = TextEditingController();
    countryController = TextEditingController();
    countryCodeController = TextEditingController(text: '+20');
    phoneController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    confirmPasswordController = TextEditingController();
    clinicNameController = TextEditingController();
    codeController = TextEditingController();
    phoneController.addListener(_onPhoneChanged);
    if (specialtiesEndpointAvailable) fetchSpecialties();
  }

  Future<void> fetchSpecialties() async {
    if (!specialtiesEndpointAvailable) return;
    specialtiesState = const DataLoading<List<SpecialtyEntity>>();
    update();
    specialtiesState =
        await FetchSpecialtiesUseCase()() ??
        DataInitial<List<SpecialtyEntity>>();
    update();
  }

  void selectSpecialty(SpecialtyEntity? value) {
    selectedSpecialty = value;
    update();
  }

  void setClinicType(String value) {
    clinicType = value;
    update();
  }

  void togglePasswordVisibility() {
    showPassword = !showPassword;
    update();
  }

  /// A code only proves the phone it was sent to.
  void _onPhoneChanged() {
    if (codePhone == null || codePhone == _phone) return;
    codePhone = null;
    codeController.clear();
    codeState = DataInitial<bool>();
    update();
  }

  Future<void> sendCode() async {
    if (isSubmitting || (codeSent && resendIn > 0)) return;
    final phone = _phone;
    state = DataInitial<ClinicRegistrationEntity>();
    codeState = const DataLoading<bool>();
    update();
    final result =
        await _requestPhoneCode(params: PhoneCodeParams(ownerPhone: phone)) ??
        DataInitial<bool>();
    if (isClosed) return;
    codeState = result;
    // The phone may have been edited while the request was running.
    if (result is DataSuccess<bool> && phone == _phone) {
      codePhone = phone;
      codeController.clear();
      _startResendTimer();
    }
    update();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    resendIn = resendDelay;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      resendIn--;
      if (resendIn <= 0) timer.cancel();
      update();
    });
  }

  String? get codeError {
    if (codeState is! DataFailed<bool>) return null;
    final title = codeState.error?.title ?? '';
    // 503: no message provider is working, so trying again now won't help.
    if (title.isEmpty ||
        title == ExceptionConstants.instance.serviceUnavailableException.tr) {
      return 'register.code_unavailable'.tr;
    }
    return title;
  }

  /// First press sends the code to the phone; the second creates the clinic.
  Future<void> submit() async {
    if (isSubmitting) return;
    integrationUnavailable =
        !registrationEndpointAvailable || !specialtiesEndpointAvailable;
    if (integrationUnavailable) {
      update();
      return;
    }
    if (globalKey.currentState?.validate() != true || selectedSpecialty == null)
      return;

    if (!codeSent) {
      await sendCode();
      return;
    }

    codeState = DataInitial<bool>();
    emit(const DataLoading<ClinicRegistrationEntity>());
    state =
        await _registerClinic(
          params: ClinicRegistrationParams(
            ownerName: fullNameController.text.trim(),
            ownerPhone: codePhone!,
            ownerPassword: passwordController.text,
            clinicName: clinicNameController.text.trim(),
            clinicType: clinicType,
            email: emailController.text.trim(),
            specialtyId: selectedSpecialty?.id ?? 0,
            otpCode: codeController.text.trim(),
          ),
        ) ??
        DataInitial<ClinicRegistrationEntity>();
    update();
    if (state is DataSuccess<ClinicRegistrationEntity>) {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      await MedDeskActions.openClinicLogin();
    }
  }

  String? requiredValidator(String? value) =>
      value == null || value.trim().isEmpty ? 'register.required'.tr : null;

  String? emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'register.required'.tr;
    if (!GetUtils.isEmail(value.trim())) return 'register.invalid_email'.tr;
    return null;
  }

  String? phoneValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'register.required'.tr;
    // Sign-up codes are only sent to Egyptian mobiles.
    if (!RegExp(r'^\+201[0125]\d{8}$').hasMatch(_phone))
      return 'register.invalid_phone'.tr;
    return null;
  }

  String? codeValidator(String? value) =>
      RegExp(r'^\d{6}$').hasMatch(value?.trim() ?? '')
      ? null
      : 'register.invalid_code'.tr;

  String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) return 'register.required'.tr;
    if (value.length < 8) return 'register.password_length'.tr;
    return null;
  }

  String? confirmPasswordValidator(String? value) {
    if (value != passwordController.text)
      return 'register.password_mismatch'.tr;
    return passwordValidator(value);
  }

  @override
  void onClose() {
    fullNameController.dispose();
    countryController.dispose();
    countryCodeController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    clinicNameController.dispose();
    codeController.dispose();
    _resendTimer?.cancel();
    super.onClose();
  }
}
