import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uptime_technician_app/app.dart';
import 'package:uptime_technician_app/core/services/tech_auth_service.dart';
import 'package:uptime_technician_app/core/utils/kyc_and_fatigue_validators.dart';
import 'package:uptime_technician_app/features/models/tech_models.dart';
import 'package:uptime_technician_app/features/providers/tech_providers.dart';

class _StrictTestTechAuthApi implements TechAuthApi {
  final Set<String> _sentPhones = {};

  @override
  Future<String> sendOtp({required String phone, String purpose = 'LOGIN'}) async {
    final normalized = LiveTechAuthApi.normalizePhone(phone);
    if (!LiveTechAuthApi.isValidIndianMobile(normalized)) {
      throw const TechAuthApiException('Invalid Indian mobile number format');
    }
    _sentPhones.add(normalized);
    return 'OTP sent successfully';
  }

  @override
  Future<TechAuthSessionPayload> verifyOtp({
    required String phone,
    required String otp,
    String industryPreference = 'INDUSTRIAL',
  }) async {
    final normalized = LiveTechAuthApi.normalizePhone(phone);
    if (!_sentPhones.contains(normalized)) {
      throw const TechAuthApiException('OTP has expired or was not requested');
    }
    if (otp != '123456') {
      throw const TechAuthApiException('Invalid OTP code', code: 'AUTH_001', statusCode: 401);
    }
    return TechAuthSessionPayload(
      accessToken: 'rs256-live-tech-jwt',
      refreshToken: 'refresh-token-tech',
      isNewUser: false,
      profile: TechnicianProfile(
        id: 201,
        fullName: 'Raju Sharma',
        phone: normalized,
        industryType: industryPreference,
        verificationLevel: 2,
        isProvisional: false,
        verificationStatus: 'VERIFIED',
        isOnline: true,
        isAvailable: true,
        isFatigueRestricted: false,
        fatigueScore: 28,
        consecutiveJobsCount: 2,
        hoursWorkedToday: 4.5,
        ratingAvg: 4.9,
        jobsCompleted: 142,
        todayEarningsInr: 2450,
        weeklyEarningsInr: 14850,
        walletBalanceInr: 8420,
        upiId: 'raju.sharma@okaxis',
      ),
    );
  }

  @override
  Future<TechAuthSessionPayload> signup({
    required String phone,
    required String otp,
    required String fullName,
    String? email,
    required String industryPreference,
    String? selectedSpecialty,
  }) async {
    final base = await verifyOtp(phone: phone, otp: otp, industryPreference: industryPreference);
    return TechAuthSessionPayload(
      accessToken: base.accessToken,
      refreshToken: base.refreshToken,
      isNewUser: true,
      profile: TechnicianProfile(
        id: 202,
        fullName: fullName,
        phone: base.profile.phone,
        industryType: industryPreference,
        verificationLevel: 2,
        isProvisional: false,
        verificationStatus: 'VERIFIED',
        isOnline: true,
        isAvailable: true,
        isFatigueRestricted: false,
        fatigueScore: 10,
        consecutiveJobsCount: 0,
        hoursWorkedToday: 0,
        ratingAvg: 5.0,
        jobsCompleted: 0,
        todayEarningsInr: 0,
        weeklyEarningsInr: 0,
        walletBalanceInr: 0,
        upiId: 'newtech@okaxis',
        selectedTradeCode: selectedSpecialty ?? 'CNC_SPINDLE_TECH',
      ),
    );
  }

  @override
  Future<TechAuthSessionPayload> refreshToken(
    String refreshToken, {
    String fallbackPhone = '',
    String fallbackIndustry = 'INDUSTRIAL',
  }) async {
    return TechAuthSessionPayload(
      accessToken: 'rs256-refreshed-tech-jwt',
      refreshToken: 'refresh-token-tech-2',
      isNewUser: false,
      profile: TechnicianProfile(
        id: 201,
        fullName: 'Raju Sharma',
        phone: fallbackPhone.isNotEmpty ? fallbackPhone : '9876500001',
        industryType: fallbackIndustry,
        verificationLevel: 2,
        isProvisional: false,
        verificationStatus: 'VERIFIED',
        isOnline: true,
        isAvailable: true,
        isFatigueRestricted: false,
        fatigueScore: 28,
        consecutiveJobsCount: 2,
        hoursWorkedToday: 4.5,
        ratingAvg: 4.9,
        jobsCompleted: 142,
        todayEarningsInr: 2450,
        weeklyEarningsInr: 14850,
        walletBalanceInr: 8420,
        upiId: 'raju.sharma@okaxis',
      ),
    );
  }

  @override
  Future<void> logout(String? refreshToken) async {}
}

void main() {
  group('UPTIME Technician App — Real OTP, Persistent Session, Fatigue & DPDP KYC Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Restricted technician is absent from matching results', () {
      const activeTech = TechnicianProfile(
        id: 1,
        fullName: 'Raju Active',
        phone: '9880011111',
        industryType: 'INDUSTRIAL',
        verificationLevel: 2,
        isProvisional: false,
        verificationStatus: 'VERIFIED',
        isOnline: true,
        isAvailable: true,
        isFatigueRestricted: false,
        fatigueScore: 20,
        consecutiveJobsCount: 2,
        hoursWorkedToday: 3.0,
        ratingAvg: 4.9,
        jobsCompleted: 50,
        todayEarningsInr: 1200,
        weeklyEarningsInr: 8000,
        walletBalanceInr: 3000,
        upiId: 'raju@okaxis',
      );

      const fatiguedTech = TechnicianProfile(
        id: 2,
        fullName: 'Suresh Fatigued',
        phone: '9880022222',
        industryType: 'INDUSTRIAL',
        verificationLevel: 3,
        isProvisional: false,
        verificationStatus: 'VERIFIED',
        isOnline: true,
        isAvailable: true,
        isFatigueRestricted: true,
        fatigueScore: 95,
        consecutiveJobsCount: 6,
        hoursWorkedToday: 10.5,
        fatigueResetAt: '2026-11-06T23:00:00Z',
        ratingAvg: 5.0,
        jobsCompleted: 200,
        todayEarningsInr: 3400,
        weeklyEarningsInr: 15000,
        walletBalanceInr: 9000,
        upiId: 'suresh@okaxis',
      );

      final results = filterEligibleTechniciansForDispatch(
        [activeTech, fatiguedTech],
        jobUrgency: 'NORMAL',
        estimatedJobCostInr: 1500,
      );

      expect(results.length, 1);
      expect(results.first.id, 1);
      expect(results.any((t) => t.id == 2), false);
    });

    test('DPDP Act 2023 guard rejects full 12-digit Aadhaar numbers', () {
      expect(KycAndFatigueValidators.containsFullAadhaarNumber('1234 5678 9012'), true);
      expect(KycAndFatigueValidators.containsFullAadhaarNumber('XXXX-XXXX-4829'), false);
    });

    test('Regulated trades HV_ELECTRICIAN and AUTO_EV_HV reject Track B (EXPERIENCED_USTAD)', () {
      expect(
        () => KycAndFatigueValidators.validateTradeTrackSelection(
          tradeCode: 'HV_ELECTRICIAN',
          verificationTrack: 'EXPERIENCED_USTAD',
        ),
        throwsArgumentError,
      );
      expect(
        () => KycAndFatigueValidators.validateTradeTrackSelection(
          tradeCode: 'AUTO_EV_HV',
          verificationTrack: 'EXPERIENCED_USTAD',
        ),
        throwsArgumentError,
      );
    });

    test('Clean White default theme & Base Zone state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(techThemeModeProvider), ThemeMode.light);
      expect(
        container.read(techBaseZoneProvider).label,
        'Peenya Industrial Cluster #4',
      );
    });

    testWidgets('First-visit technician login strictly rejects invalid OTP and persists session after valid OTP',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [techAuthApiProvider.overrideWithValue(_StrictTestTechAuthApi())],
          child: const UptimeTechnicianApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('UPTIME Technician Portal'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, '10-Digit Mobile Number'), '9876500001');
      // Without accepting Terms & Conditions, Send OTP MUST be blocked
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Specialist Terms & Conditions'), findsOneWidget);

      // Accept Terms & Conditions -> Send OTP proceeds
      await tester.tap(find.byKey(const Key('tech_terms_checkbox')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();

      // Wrong 6-digit OTP MUST be rejected!
      await tester.enterText(find.widgetWithText(TextField, '6-Digit SMS OTP'), '999999');
      await tester.tap(find.text('Verify OTP & Enter Field App'));
      await tester.pumpAndSettle();
      expect(find.text('Invalid OTP code'), findsOneWidget);
      expect(find.text('UPTIME Technician Portal'), findsOneWidget);

      // Valid OTP succeeds & persists session!
      await tester.enterText(find.widgetWithText(TextField, '6-Digit SMS OTP'), '123456');
      await tester.tap(find.text('Verify OTP & Enter Field App'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Good morning, Raju Sharma!'), findsOneWidget);
      expect(find.textContaining('ONLINE & AVAILABLE'), findsOneWidget);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('uptime_tech_access_token'), 'rs256-live-tech-jwt');
    });

    testWidgets('Returning technician skips login screen and opens directly into Field Workstation HUD',
        (tester) async {
      const savedProfile = TechnicianProfile(
        id: 201,
        fullName: 'Raju Sharma',
        phone: '9876500001',
        industryType: 'INDUSTRIAL',
        verificationLevel: 2,
        isProvisional: false,
        verificationStatus: 'VERIFIED',
        isOnline: true,
        isAvailable: true,
        isFatigueRestricted: false,
        fatigueScore: 25,
        consecutiveJobsCount: 2,
        hoursWorkedToday: 4.5,
        ratingAvg: 4.9,
        jobsCompleted: 142,
        todayEarningsInr: 2450,
        weeklyEarningsInr: 14850,
        walletBalanceInr: 8420,
        upiId: 'raju.sharma@okaxis',
      );
      SharedPreferences.setMockInitialValues({
        'uptime_tech_access_token': 'persisted-tech-jwt',
        'uptime_tech_refresh_token': 'persisted-tech-refresh',
        'uptime_tech_profile_json': jsonEncode(savedProfile.toJson()),
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [techAuthApiProvider.overrideWithValue(_StrictTestTechAuthApi())],
          child: const UptimeTechnicianApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Must NOT show login screen!
      expect(find.text('UPTIME Technician Portal'), findsNothing);
      expect(find.textContaining('Good morning, Raju Sharma!'), findsOneWidget);
      expect(find.textContaining('ONLINE & AVAILABLE'), findsOneWidget);
    });

    testWidgets('Restored fatigue-restricted technician enforces mandatory rest lock and blocks dispatch acceptance',
        (tester) async {
      const fatiguedProfile = TechnicianProfile(
        id: 205,
        fullName: 'Suresh Fatigued',
        phone: '9876500005',
        industryType: 'INDUSTRIAL',
        verificationLevel: 3,
        isProvisional: false,
        verificationStatus: 'VERIFIED',
        isOnline: false,
        isAvailable: false,
        isFatigueRestricted: true,
        fatigueScore: 95,
        consecutiveJobsCount: 6,
        hoursWorkedToday: 10.5,
        fatigueResetAt: '2026-12-04T06:00:00Z',
        ratingAvg: 4.9,
        jobsCompleted: 210,
        todayEarningsInr: 3600,
        weeklyEarningsInr: 18400,
        walletBalanceInr: 8420,
        upiId: 'suresh@okaxis',
      );
      SharedPreferences.setMockInitialValues({
        'uptime_tech_access_token': 'persisted-fatigued-jwt',
        'uptime_tech_refresh_token': 'persisted-fatigued-refresh',
        'uptime_tech_profile_json': jsonEncode(fatiguedProfile.toJson()),
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [techAuthApiProvider.overrideWithValue(_StrictTestTechAuthApi())],
          child: const UptimeTechnicianApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('MANDATORY REST LOCK'), findsOneWidget);
      expect(find.text('REST'), findsOneWidget);
      expect(find.text('ONLINE & AVAILABLE'), findsNothing);

      // Accept Dispatch button must be disabled when profile is fatigue-restricted
      final acceptBtn = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Accept Dispatch').first,
      );
      expect(acceptBtn.onPressed, isNull);
    });
  });
}
