import 'package:coursaty/src/core/network_structure/resources/data_state/data_state.dart';
import 'package:coursaty/src/core/network_structure/resources/errors/error_model.dart';
import 'package:coursaty/src/features/clinic_onboarding/core/params/clinic_registration_params.dart';
import 'package:coursaty/src/features/clinic_onboarding/core/params/phone_code_params.dart';
import 'package:coursaty/src/features/clinic_onboarding/domain/entities/specialty_entity.dart';
import 'package:coursaty/src/features/clinic_onboarding/domain/use_cases/register_clinic_use_case.dart';
import 'package:coursaty/src/features/clinic_onboarding/domain/use_cases/request_phone_code_use_case.dart';
import 'package:coursaty/src/features/clinic_onboarding/presentation/controllers/clinic_registration_controller.dart';
import 'package:coursaty/src/features/clinic_onboarding/presentation/widgets/registration_form.dart';
import 'package:coursaty/src/landing/core/i18n/landing_translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _Translations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'en_US': landingEnUS,
    'ar_AE': landingArAE,
  };
}

DataState<T> _failed<T>(String title) =>
    DataFailed<T>(ErrorModel(title: title, type: ErrorType.serverSide));

class _FakeCode extends RequestPhoneCodeUseCase {
  final phones = <String>[];
  DataState<bool> answer = const DataSuccess<bool>(true);

  @override
  Future<DataState<bool>>? call({PhoneCodeParams? params}) async {
    phones.add(params!.ownerPhone);
    return answer;
  }
}

/// Refuses every sign-up, so the success redirect never runs in a test.
class _FakeRegister extends RegisterClinicUseCase {
  final sent = <Map<String, dynamic>>[];

  @override
  Future<DataState<ClinicRegistrationEntity>>? call({
    ClinicRegistrationParams? params,
  }) async {
    sent.add(params!.toJson());
    return _failed('Wrong code');
  }
}

/// The specialties list comes from the network, which tests don't have.
class _Controller extends ClinicRegistrationController {
  _Controller({super.requestPhoneCode, super.registerClinic});

  @override
  Future<void> fetchSpecialties() async {}
}

void main() {
  late _FakeCode code;
  late _FakeRegister register;
  late ClinicRegistrationController controller;

  Future<void> mount(
    WidgetTester tester, {
    Size size = const Size(800, 1800),
    Locale locale = const Locale('en', 'US'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Get.testMode = true;
    code = _FakeCode();
    register = _FakeRegister();
    controller = Get.put<ClinicRegistrationController>(
      _Controller(requestPhoneCode: code, registerClinic: register),
    );
    addTearDown(Get.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, _) => GetMaterialApp(
          locale: locale,
          translations: _Translations(),
          home: const Scaffold(
            body: SingleChildScrollView(child: RegistrationForm()),
          ),
        ),
      ),
    );
    controller
      ..fullNameController.text = 'Dr Mona'
      ..countryController.text = 'Egypt'
      ..phoneController.text = '01012345678'
      ..emailController.text = 'mona@example.com'
      ..passwordController.text = 'secret-123'
      ..confirmPasswordController.text = 'secret-123'
      ..clinicNameController.text = 'Mona Clinic'
      ..selectSpecialty(
        const SpecialtyEntity(
          id: 4,
          nameAr: 'x',
          nameEn: 'x',
          status: 'active',
        ),
      );
    await tester.pump();
  }

  /// Leaving the page must stop the resend countdown.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await Get.delete<ClinicRegistrationController>(force: true);
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('asks for a phone code first, then registers with it', (
    tester,
  ) async {
    await mount(tester);
    expect(find.text('Verification code'), findsNothing);

    await press(tester, 'Send verification code');
    expect(code.phones, ['+201012345678']);
    expect(register.sent, isEmpty);
    expect(find.text('Verification code'), findsOneWidget);

    await press(tester, 'Create clinic');
    expect(register.sent, isEmpty);
    expect(find.text('Enter the 6-digit code.'), findsOneWidget);

    controller.codeController.text = '123456';
    await press(tester, 'Create clinic');
    expect(register.sent.single['otp_code'], '123456');
    expect(register.sent.single['owner_phone'], '+201012345678');
    // The server's own reason is shown, and the code can be typed again.
    expect(find.text('Wrong code'), findsOneWidget);
    expect(find.text('Verification code'), findsOneWidget);
    await close(tester);
  });

  testWidgets('waits a minute before sending again', (tester) async {
    await mount(tester);
    await press(tester, 'Send verification code');
    await controller.sendCode();
    expect(code.phones, hasLength(1));
    expect(find.text('Send again in 60 s'), findsOneWidget);

    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await press(tester, 'Send the code again');
    expect(code.phones, hasLength(2));
    await close(tester);
  });

  testWidgets('a changed phone needs its own code', (tester) async {
    await mount(tester);
    await press(tester, 'Send verification code');
    controller.codeController.text = '123456';
    controller.phoneController.text = '01112345678';
    await tester.pump();
    expect(controller.codeController.text, isEmpty);
    await press(tester, 'Send verification code');
    expect(code.phones, ['+201012345678', '+201112345678']);
    expect(register.sent, isEmpty);
    await close(tester);
  });

  testWidgets('shows why a code was not sent and stays on the first step', (
    tester,
  ) async {
    await mount(tester);
    code.answer = _failed('This phone is already registered');
    await press(tester, 'Send verification code');
    expect(find.text('This phone is already registered'), findsOneWidget);
    expect(find.text('Verification code'), findsNothing);

    code.answer = _failed('ex_service_unavailable');
    await press(tester, 'Send verification code');
    expect(find.textContaining('could not be sent right now'), findsOneWidget);
  });

  testWidgets('only Egyptian mobiles are accepted', (tester) async {
    await mount(tester);
    controller.phoneController.text = '0223456789';
    await press(tester, 'Send verification code');
    expect(code.phones, isEmpty);
    expect(find.text('Enter a valid Egyptian mobile number.'), findsOneWidget);
  });

  // A layout overflow fails the test by itself.
  testWidgets('the code step fits a small Arabic phone', (tester) async {
    await mount(
      tester,
      size: const Size(320, 1800),
      locale: const Locale('ar', 'AE'),
    );
    await press(tester, 'أرسل كود التأكيد');
    expect(find.text('كود التأكيد'), findsOneWidget);
    expect(find.text('أنشئ العيادة'), findsOneWidget);
    await close(tester);
  });
}
