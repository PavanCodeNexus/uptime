import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uptime_owner_app/app.dart';
import 'package:uptime_owner_app/core/services/owner_auth_service.dart';
import 'package:uptime_owner_app/core/services/owner_payment_service.dart';
import 'package:uptime_owner_app/core/utils/format_utils.dart';
import 'package:uptime_owner_app/features/data/atoz_catalog.dart';
import 'package:uptime_owner_app/features/models/owner_models.dart';
import 'package:uptime_owner_app/features/providers/owner_providers.dart';

class _StrictTestOwnerAuthApi implements OwnerAuthApi {
  final Set<String> _sentPhones = {};

  @override
  Future<String> sendOtp({required String phone, String purpose = 'LOGIN'}) async {
    final normalized = LiveOwnerAuthApi.normalizePhone(phone);
    if (!LiveOwnerAuthApi.isValidIndianMobile(normalized)) {
      throw const AuthApiException('Invalid Indian mobile number format');
    }
    _sentPhones.add(normalized);
    return 'OTP sent successfully';
  }

  @override
  Future<AuthSessionPayload> verifyOtp({
    required String phone,
    required String otp,
    required String industryPreference,
  }) async {
    final normalized = LiveOwnerAuthApi.normalizePhone(phone);
    if (!_sentPhones.contains(normalized)) {
      throw const AuthApiException('OTP has expired or was not requested');
    }
    if (otp != '123456') {
      throw const AuthApiException('Invalid OTP code', code: 'AUTH_001', statusCode: 401);
    }
    return AuthSessionPayload(
      accessToken: 'rs256-live-owner-jwt',
      refreshToken: 'refresh-token-owner',
      isNewUser: false,
      user: OwnerUser(
        id: 1,
        fullName: 'Ramesh Sharma (MSME Owner)',
        phone: normalized,
        email: 'ramesh@peenyacnc.in',
        industryPreference: industryPreference,
        city: 'Bengaluru, KA',
      ),
    );
  }

  @override
  Future<AuthSessionPayload> signup({
    required String phone,
    required String otp,
    required String fullName,
    String? email,
    required String industryPreference,
  }) async {
    final base = await verifyOtp(phone: phone, otp: otp, industryPreference: industryPreference);
    return AuthSessionPayload(
      accessToken: base.accessToken,
      refreshToken: base.refreshToken,
      isNewUser: true,
      user: OwnerUser(
        id: 2,
        fullName: fullName,
        phone: base.user.phone,
        email: email ?? '',
        industryPreference: industryPreference,
        city: 'Bengaluru, KA',
      ),
    );
  }

  @override
  Future<AuthSessionPayload> refreshToken(
    String refreshToken, {
    String fallbackPhone = '',
    String fallbackIndustry = 'INDUSTRIAL',
  }) async {
    return AuthSessionPayload(
      accessToken: 'rs256-refreshed-owner-jwt',
      refreshToken: 'refresh-token-owner-2',
      isNewUser: false,
      user: OwnerUser(
        id: 1,
        fullName: 'Ramesh Sharma (MSME Owner)',
        phone: fallbackPhone.isNotEmpty ? fallbackPhone : '9876543210',
        email: 'ramesh@peenyacnc.in',
        industryPreference: fallbackIndustry,
        city: 'Bengaluru, KA',
      ),
    );
  }

  @override
  Future<void> logout(String? refreshToken) async {}
}

class _FakeOwnerPaymentService implements OwnerPaymentService {
  bool shouldCancel = false;
  int callCount = 0;

  @override
  Future<VerifiedPaymentResult> payWithRazorpay({
    required double amountInr,
    required String description,
    required String purpose,
    required OwnerUser user,
    int? jobId,
  }) async {
    callCount++;
    if (shouldCancel) {
      throw const PaymentFlowException('Payment cancelled by user.');
    }
    return VerifiedPaymentResult(
      orderId: 'order_RzpLiveTest991',
      paymentId: 'pay_RzpLiveTest991',
      status: 'ESCROW_HELD',
      checkoutMode: 'RAZORPAY_TEST',
      amountInr: amountInr,
    );
  }
}

void main() {
  group('UPTIME Owner App — Guest-First 3-Sector UX, Real OTP & Persistent Session Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Clean White default theme & default Peenya facility state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(themeModeProvider), ThemeMode.light);
      expect(container.read(selectedLocationProvider).label, 'Peenya Factory Unit #4');
    });

    test('Formats Indian Rupees (INR) with lakhs/thousands separators', () {
      expect(FormatUtils.formatInr(850), '₹850');
      expect(FormatUtils.formatInr(1240), '₹1,240');
      expect(FormatUtils.formatInr(100000), '₹1,00,000');
    });

    test('Fatigue-restricted technician is absent from matching results', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final ranked = await container.read(rankedTechniciansProvider('INDUSTRIAL').future);
      expect(ranked.isNotEmpty, true);
      expect(ranked.any((t) => t.isFatigueRestricted), false);
      expect(ranked.any((t) => t.fullName.contains('Suresh Kumar')), false);
    });

    testWidgets('Owner App opens in Guest Mode with all 3 sectors (Industries, Automobile, Electronics)',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [ownerAuthApiProvider.overrideWithValue(_StrictTestOwnerAuthApi())],
          child: const UptimeOwnerApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Opens straight into Home in Guest Mode (NO login wall!)
      expect(find.text('Industries'), findsOneWidget);
      expect(find.text('Automobile'), findsOneWidget);
      expect(find.text('Electronics'), findsOneWidget);
      expect(find.text('Factory Breakdown? Spindle or Boiler Down?'), findsOneWidget);

      // Switch to Automobile -> shows Automobile hero & 60s Highway SOS FAB
      await tester.tap(find.text('Automobile'));
      await tester.pumpAndSettle();
      expect(find.text('Stranded on Highway or Vehicle Breakdown?'), findsOneWidget);
      expect(find.text('60s Highway SOS'), findsOneWidget);

      // Switch to Electronics -> shows Electronics hero
      await tester.tap(find.text('Electronics'));
      await tester.pumpAndSettle();
      expect(find.text('Inverter AC Not Cooling or Board Fault?'), findsOneWidget);
    });

    testWidgets('Booking as Guest triggers real OTP sheet, rejects wrong OTP, and persists session after valid OTP',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [ownerAuthApiProvider.overrideWithValue(_StrictTestOwnerAuthApi())],
          child: const UptimeOwnerApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Book Technician as Guest -> opens Service Auth Bottom Sheet
      await tester.ensureVisible(find.text('Book Technician'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Book Technician'));
      await tester.pumpAndSettle();
      expect(find.text('Owner Verification'), findsOneWidget);

      // Enter phone -> without accepting Terms & Conditions, Send OTP MUST be blocked
      await tester.enterText(find.widgetWithText(TextFormField, '10-Digit Mobile Number'), '9876543210');
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Terms & Conditions'), findsWidgets);

      // Accept Terms & Conditions -> Send OTP proceeds
      await tester.tap(find.byKey(const Key('owner_terms_checkbox')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();

      // Enter WRONG random 6-digit OTP -> strictly rejected!
      await tester.enterText(find.widgetWithText(TextFormField, 'Enter 6-Digit SMS OTP'), '000000');
      await tester.tap(find.text('Verify OTP & Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Invalid OTP code'), findsOneWidget);
      expect(find.text('Owner Verification'), findsOneWidget);

      // Enter valid backend OTP -> signs in, saves to SharedPreferences & books!
      await tester.enterText(find.widgetWithText(TextFormField, 'Enter 6-Digit SMS OTP'), '123456');
      await tester.tap(find.text('Verify OTP & Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Owner Verification'), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('uptime_owner_access_token'), 'rs256-live-owner-jwt');
    });

    testWidgets('Returning signed-in Owner restores session automatically and books without auth sheet',
        (tester) async {
      const savedUser = OwnerUser(
        id: 1,
        fullName: 'Ramesh Sharma',
        phone: '9876543210',
        email: 'ramesh@peenyacnc.in',
        industryPreference: 'INDUSTRIAL',
        city: 'Bengaluru, KA',
      );
      SharedPreferences.setMockInitialValues({
        'uptime_owner_access_token': 'persisted-jwt-token',
        'uptime_owner_refresh_token': 'persisted-refresh',
        'uptime_owner_user_json': jsonEncode(savedUser.toJson()),
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [ownerAuthApiProvider.overrideWithValue(_StrictTestOwnerAuthApi())],
          child: const UptimeOwnerApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Sign In pill is gone (user already restored!)
      expect(find.text('Sign In'), findsNothing);
      // Tapping Book Technician books directly without showing Owner Verification sheet
      await tester.ensureVisible(find.text('Book Technician'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Book Technician'));
      await tester.pumpAndSettle();
      expect(find.text('Owner Verification'), findsNothing);
      expect(find.text('Your Service Bookings'), findsOneWidget);
    });

    testWidgets('Razorpay Spares checkout handles cancelled payment safely and clears cart only after verified success',
        (tester) async {
      const savedUser = OwnerUser(
        id: 1,
        fullName: 'Ramesh Sharma',
        phone: '9876543210',
        email: 'ramesh@peenyacnc.in',
        industryPreference: 'INDUSTRIAL',
        city: 'Bengaluru, KA',
      );
      SharedPreferences.setMockInitialValues({
        'uptime_owner_access_token': 'persisted-jwt-token',
        'uptime_owner_refresh_token': 'persisted-refresh',
        'uptime_owner_user_json': jsonEncode(savedUser.toJson()),
      });

      final fakePay = _FakeOwnerPaymentService()..shouldCancel = true;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ownerAuthApiProvider.overrideWithValue(_StrictTestOwnerAuthApi()),
            ownerPaymentServiceProvider.overrideWithValue(fakePay),
          ],
          child: const UptimeOwnerApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Spares tab & add first part to cart
      await tester.tap(find.text('Spares'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add').first);
      await tester.pumpAndSettle();
      expect(find.text('Pay via Razorpay'), findsOneWidget);

      // 1. Cancelled Razorpay checkout must keep item in cart
      await tester.tap(find.text('Pay via Razorpay'));
      await tester.pumpAndSettle();
      expect(fakePay.callCount, 1);
      expect(find.text('Pay via Razorpay'), findsOneWidget);

      // 2. Verified Razorpay payment clears cart & shows confirmation
      fakePay.shouldCancel = false;
      await tester.tap(find.text('Pay via Razorpay'));
      await tester.pumpAndSettle();
      expect(fakePay.callCount, 2);
      expect(find.text('Pay via Razorpay'), findsNothing);
    });

    testWidgets('Live A-to-Z search bar finds exact machine (Boiler) and matches certified technicians',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [ownerAuthApiProvider.overrideWithValue(_StrictTestOwnerAuthApi())],
          child: const UptimeOwnerApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Type "Boiler" into Home search bar -> live A-Z match appears
      await tester.enterText(find.byType(TextField).first, 'Boiler');
      await tester.pumpAndSettle();
      expect(find.text('Boiler Technician'), findsOneWidget);

      // Tap Boiler Technician -> opens matched verified technicians sheet with 40/60 badge
      await tester.tap(find.text('Boiler Technician'));
      await tester.pumpAndSettle();
      expect(find.textContaining('MATCHED VERIFIED TECHNICIANS'), findsOneWidget);
      expect(find.text('40% Distance • 60% Skill'), findsOneWidget);
      expect(find.text('Manjunath R. Hegde'), findsOneWidget);
    });

    test('Domain-adaptive 40/60 (Industrial), 60/40 (Automobile) & 35/65 (Electronics) scoring math works accurately', () {
      const sampleTech = CatalogTechnician(
        id: 901,
        fullName: 'Test Engineer',
        sector: 'INDUSTRIAL',
        tradeTitle: 'CNC Specialist',
        cluster: 'Peenya',
        verificationLevel: 3,
        rating: 4.5,
        jobsCompleted: 100,
        experienceYears: 4,
        distanceKm: 0.0,
        etaMinutes: 5,
        baseRateInr: 1000,
        badges: ['L3 Master'],
        keywords: ['cnc'],
      );

      final ind = computeDomainMatchScore(sampleTech, sector: 'INDUSTRIAL', hasExactSkill: true);
      expect(ind.weightProfile, '40/60');
      expect(ind.distanceWeight, 40.0);
      expect(ind.skillWeight, 60.0);
      expect(ind.distancePoints, 40.0);
      expect(ind.skillPoints, 60.0);

      final auto = computeDomainMatchScore(sampleTech, sector: 'AUTOMOBILE', hasExactSkill: true);
      expect(auto.weightProfile, '60/40');
      expect(auto.distanceWeight, 60.0);
      expect(auto.skillWeight, 40.0);
      expect(auto.distancePoints, 60.0);

      final elec = computeDomainMatchScore(sampleTech, sector: 'ELECTRONICS', hasExactSkill: true);
      expect(elec.weightProfile, '35/65');
      expect(elec.distanceWeight, 35.0);
      expect(elec.skillWeight, 65.0);
      expect(elec.skillPoints, 65.0);
    });

    test('Mandatory specialty credentials and exact-skill separation filter unqualified candidates', () {
      // Boiler Technician requires IBR certification -> only Manjunath R. Hegde qualifies
      final boiler = kAtoZSpecialties.firstWhere((s) => s.id == 'IND-boiler_repair');
      final boilerMatches = matchScoredTechniciansForSpecialty(boiler, limit: 4);
      expect(boilerMatches.length, 1);
      expect(boilerMatches.first.technician.fullName, 'Manjunath R. Hegde');
      expect(boilerMatches.first.breakdown.hasExactSkill, true);

      // EV Battery Specialist requires HV EV certification -> 12V roadside mechanic must NOT match
      final evBattery = kAtoZSpecialties.firstWhere((s) => s.id == 'AUTO-ev_battery_specialist');
      final evMatches = matchScoredTechniciansForSpecialty(evBattery, limit: 4);
      expect(evMatches.length, 1);
      expect(evMatches.first.technician.fullName, 'Arun Prakash Nair');
      expect(evMatches.any((m) => m.technician.fullName.contains('Santosh Kumar Yadav')), false);

      // Uncertified EV-like specialty still must not give exact-skill points to 12V roadside mechanic
      const uncertifiedEv = AtoZSpecialty(
        id: 'AUTO-test_ev',
        letter: 'E',
        sector: 'AUTOMOBILE',
        title: 'EV Battery Pack Diagnostics',
        fixes: 'high-voltage battery pack and BMS',
        industryContext: 'EV',
        certification: '',
        tag: 'ev_battery_pack',
        baseRateInr: 1000,
        nearbyCount: 10,
      );
      final evScored = matchScoredTechniciansForSpecialty(uncertifiedEv, limit: 6);
      final santosh = evScored.firstWhere((m) => m.technician.id == 302);
      final arun = evScored.firstWhere((m) => m.technician.id == 301);
      expect(arun.breakdown.hasExactSkill, true);
      expect(santosh.breakdown.hasExactSkill, false);
    });
  });
}
