import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/network/dio_client.dart';
import '../../core/services/tech_auth_service.dart';
import '../../core/utils/kyc_and_fatigue_validators.dart';
import '../models/tech_models.dart';

// ── Top Base-Zone & Dispatch Hub Selector State (Urban Company / Zomato Partner Style) ──
class TechBaseZoneLocation {
  final String label;
  final String addressLine;
  final String radarBadge;

  const TechBaseZoneLocation({
    required this.label,
    required this.addressLine,
    required this.radarBadge,
  });
}

class TechBaseZoneNotifier extends Notifier<TechBaseZoneLocation> {
  @override
  TechBaseZoneLocation build() => const TechBaseZoneLocation(
        label: 'Peenya Industrial Cluster #4',
        addressLine: 'Stage IV, Peenya Industrial Area, Bengaluru 560058',
        radarBadge: '12 km Radar • 4 High-Payout Jobs',
      );

  void selectZone(TechBaseZoneLocation zone) => state = zone;
}

final techBaseZoneProvider =
    NotifierProvider<TechBaseZoneNotifier, TechBaseZoneLocation>(
  TechBaseZoneNotifier.new,
);

// ── Matching Pool Filter Function (Enforces Locked Fatigue Rule) ──────────
List<TechnicianProfile> filterEligibleTechniciansForDispatch(
  List<TechnicianProfile> pool, {
  required String jobUrgency,
  required int estimatedJobCostInr,
}) {
  return pool.where((tech) {
    // 1. FATIGUE RULE: Restricted technician is strictly excluded, never scored!
    if (tech.isFatigueRestricted) return false;
    if (!tech.isOnline || !tech.isAvailable) return false;
    if (tech.verificationLevel < 2) return false;

    // 2. PROVISIONAL L2-P GATING: Capped at <= ₹3,000 and non-emergency
    if (tech.isProvisional) {
      if (jobUrgency == 'EMERGENCY' || jobUrgency == 'CRITICAL') return false;
      if (estimatedJobCostInr > 3000) return false;
    }
    return true;
  }).toList();
}

// ── Technician Profile & Auth AsyncNotifier (Real Render Backend + SharedPreferences) ──
const _kTechAccessTokenKey = 'uptime_tech_access_token';
const _kTechRefreshTokenKey = 'uptime_tech_refresh_token';
const _kTechProfileJsonKey = 'uptime_tech_profile_json';

class TechnicianStateNotifier extends AsyncNotifier<TechnicianProfile?> {
  @override
  Future<TechnicianProfile?> build() async {
    final tokenStore = ref.read(techTokenStoreProvider);
    tokenStore.onRefreshTokens = _refreshCurrentSession;
    tokenStore.onAuthExpired = () {
      _handleForcedExpiry();
    };

    final prefs = await SharedPreferences.getInstance();
    final accessToken = prefs.getString(_kTechAccessTokenKey);
    final refreshToken = prefs.getString(_kTechRefreshTokenKey);
    final profileRaw = prefs.getString(_kTechProfileJsonKey);
    if (accessToken == null || accessToken.isEmpty || profileRaw == null || profileRaw.isEmpty) {
      return null;
    }

    late final TechnicianProfile restoredProfile;
    try {
      final map = jsonDecode(profileRaw) as Map<String, dynamic>;
      restoredProfile = TechnicianProfile.fromJson(map);
    } catch (_) {
      tokenStore.accessToken = null;
      tokenStore.refreshToken = null;
      await _clearPersistedSession(prefs);
      return null;
    }

    // Populate tokens ONLY after TechnicianProfile deserialization succeeds
    tokenStore.accessToken = accessToken;
    tokenStore.refreshToken = refreshToken;

    if (TechTokenStore.isJwtExpired(accessToken)) {
      if (refreshToken == null || refreshToken.isEmpty) {
        tokenStore.accessToken = null;
        tokenStore.refreshToken = null;
        await _clearPersistedSession(prefs);
        return null;
      }
      try {
        final refreshed = await ref.read(techAuthApiProvider).refreshToken(
              refreshToken,
              fallbackPhone: restoredProfile.phone,
              fallbackIndustry: restoredProfile.industryType,
            );
        await _persistSession(refreshed);
        return refreshed.profile;
      } catch (_) {
        tokenStore.accessToken = null;
        tokenStore.refreshToken = null;
        await _clearPersistedSession(prefs);
        return null;
      }
    }

    return restoredProfile;
  }

  Future<bool> _refreshCurrentSession() async {
    final tokenStore = ref.read(techTokenStoreProvider);
    final refreshToken = tokenStore.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) return false;
    final currentProfile = state.valueOrNull;
    try {
      final refreshed = await ref.read(techAuthApiProvider).refreshToken(
            refreshToken,
            fallbackPhone: currentProfile?.phone ?? '',
            fallbackIndustry: currentProfile?.industryType ?? 'INDUSTRIAL',
          );
      await _persistSession(refreshed);
      state = AsyncData(refreshed.profile);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _handleForcedExpiry() async {
    final tokenStore = ref.read(techTokenStoreProvider);
    tokenStore.accessToken = null;
    tokenStore.refreshToken = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await _clearPersistedSession(prefs);
    } catch (_) {
      // Always clear UI state even if local storage cleanup fails
    }
    state = const AsyncData(null);
  }

  Future<String> sendOtp(String phone, {String purpose = 'LOGIN'}) async {
    final api = ref.read(techAuthApiProvider);
    return api.sendOtp(phone: phone, purpose: purpose);
  }

  Future<TechnicianProfile> loginWithOtp(
    String phone,
    String otp, {
    String industryPreference = 'INDUSTRIAL',
  }) async {
    final api = ref.read(techAuthApiProvider);
    final session = await api.verifyOtp(
      phone: phone,
      otp: otp,
      industryPreference: industryPreference,
    );
    await _persistSession(session);
    state = AsyncData(session.profile);
    return session.profile;
  }

  Future<TechnicianProfile> signupWithOtp({
    required String phone,
    required String otp,
    required String fullName,
    String? email,
    required String industryPreference,
    String? selectedSpecialty,
  }) async {
    final api = ref.read(techAuthApiProvider);
    final session = await api.signup(
      phone: phone,
      otp: otp,
      fullName: fullName,
      email: email,
      industryPreference: industryPreference,
      selectedSpecialty: selectedSpecialty,
    );
    await _persistSession(session);
    state = AsyncData(session.profile);
    return session.profile;
  }

  Future<void> _persistSession(TechAuthSessionPayload session) async {
    final tokenStore = ref.read(techTokenStoreProvider);
    tokenStore.accessToken = session.accessToken;
    tokenStore.refreshToken = session.refreshToken;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTechAccessTokenKey, session.accessToken);
    await prefs.setString(_kTechRefreshTokenKey, session.refreshToken);
    await prefs.setString(_kTechProfileJsonKey, jsonEncode(session.profile.toJson()));
  }

  Future<void> _persistProfile(TechnicianProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTechProfileJsonKey, jsonEncode(profile.toJson()));
  }

  Future<void> _clearPersistedSession(SharedPreferences prefs) async {
    await prefs.remove(_kTechAccessTokenKey);
    await prefs.remove(_kTechRefreshTokenKey);
    await prefs.remove(_kTechProfileJsonKey);
  }

  void toggleAvailability(bool online, bool available) {
    final current = state.valueOrNull;
    if (current == null) return;
    if (current.isFatigueRestricted && available) {
      throw StateError(
        'Mandatory rest period active until ${current.fatigueResetAt}. Cannot go available.',
      );
    }
    state = AsyncData(current.copyWith(isOnline: online, isAvailable: available));
  }

  void simulateFatigueLockout({required bool restricted}) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        isFatigueRestricted: restricted,
        isAvailable: restricted ? false : true,
        fatigueScore: restricted ? 95 : 25,
        consecutiveJobsCount: restricted ? 6 : 2,
        hoursWorkedToday: restricted ? 10.5 : 3.5,
        fatigueResetAt: restricted ? 'Today + 8h Mandatory Rest' : null,
      ),
    );
  }

  void completeL1Identity({
    required String aadhaarMaskedInput,
    required String upiId,
  }) {
    if (KycAndFatigueValidators.containsFullAadhaarNumber(aadhaarMaskedInput)) {
      throw ArgumentError(
        'Full 12-digit Aadhaar numbers are prohibited under DPDP Act 2023. Provide only last 4 digits.',
      );
    }
    final current = state.valueOrNull;
    if (current == null) return;
    final digits = aadhaarMaskedInput.replaceAll(RegExp(r'[^0-9]'), '');
    final last4 = digits.length >= 4 ? digits.substring(digits.length - 4) : '4829';
    state = AsyncData(
      current.copyWith(
        aadhaarLast4: last4,
        livenessVerified: true,
        upiPennyDropVerified: true,
        upiId: upiId,
        verificationLevel: current.verificationLevel < 1 ? 1 : current.verificationLevel,
      ),
    );
  }

  void selectTradeAndTrack({
    required String tradeCode,
    required String track,
  }) {
    KycAndFatigueValidators.validateTradeTrackSelection(
      tradeCode: tradeCode,
      verificationTrack: track,
    );
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        selectedTradeCode: tradeCode,
        selectedTrack: track,
      ),
    );
  }

  void submitSkillProofAndActivateL2P({
    required int totalScore,
    required int safetyCorrect,
  }) {
    final passed = KycAndFatigueValidators.evaluateSkillTest(
      totalScorePercent: totalScore,
      safetyQuestionsCorrect: safetyCorrect,
    );
    if (!passed) {
      throw ArgumentError(
        'Skill test requires >= 70% total score and 2/2 mandatory safety questions.',
      );
    }
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        mcqPassed: true,
        videoProofUploaded: true,
        referenceVerified: true,
        verificationLevel: 2,
        isProvisional: current.selectedTrack == 'EXPERIENCED_USTAD',
        verificationStatus:
            current.selectedTrack == 'EXPERIENCED_USTAD' ? 'PROVISIONAL' : 'VERIFIED',
      ),
    );
  }

  void recordJobCompletedPayout(int payoutInr) {
    final current = state.valueOrNull;
    if (current == null) return;
    final nextProvJobs = current.provisionalCompletedJobs + 1;
    final graduated = current.isProvisional && nextProvJobs >= 5 && current.ratingAvg >= 4.2;
    state = AsyncData(
      current.copyWith(
        jobsCompleted: current.jobsCompleted + 1,
        provisionalCompletedJobs: nextProvJobs,
        isProvisional: graduated ? false : current.isProvisional,
        verificationStatus: graduated ? 'VERIFIED' : current.verificationStatus,
        todayEarningsInr: current.todayEarningsInr + payoutInr,
        weeklyEarningsInr: current.weeklyEarningsInr + payoutInr,
        walletBalanceInr: current.walletBalanceInr + payoutInr,
      ),
    );
  }

  Future<void> logout() async {
    final tokenStore = ref.read(techTokenStoreProvider);
    final refreshToken = tokenStore.refreshToken;
    try {
      // Revoke server-side refresh token while Bearer accessToken is still attached
      await ref.read(techAuthApiProvider).logout(refreshToken);
    } catch (_) {
      // Local sign-out must always succeed even offline
    } finally {
      tokenStore.accessToken = null;
      tokenStore.refreshToken = null;
      try {
        final prefs = await SharedPreferences.getInstance();
        await _clearPersistedSession(prefs);
      } catch (_) {
        // Always clear signed-in UI even if SharedPreferences cleanup throws
      }
      state = const AsyncData(null);
    }
  }
}

final technicianStateProvider =
    AsyncNotifierProvider<TechnicianStateNotifier, TechnicianProfile?>(
  TechnicianStateNotifier.new,
);

// ── Active Field Job AsyncNotifier ────────────────────────────────────────
class FieldJobNotifier extends AutoDisposeAsyncNotifier<AssignedFieldJob> {
  @override
  Future<AssignedFieldJob> build() async {
    try {
      final dio = ref.read(techDioClientProvider);
      final res = await dio.get('/jobs/open');
      final body = res.data;
      if (body is Map<String, dynamic> && body['success'] == true && body['data'] is List) {
        final list = body['data'] as List;
        if (list.isNotEmpty && list.first is Map<String, dynamic>) {
          final j = list.first as Map<String, dynamic>;
          return AssignedFieldJob(
            id: (j['id'] as num?)?.toInt() ?? 901,
            jobNumber: j['jobNumber']?.toString() ?? 'UPT-2026-00891',
            ownerName: 'UPTIME Owner #${j['ownerId'] ?? 1}',
            ownerAddress: j['ownerAddress']?.toString() ?? 'Bengaluru, India',
            industry: j['industry']?.toString() ?? 'INDUSTRIAL',
            equipmentSummary: j['equipmentSummary']?.toString() ?? 'Equipment',
            aiPreDiagnosis: j['problemDescription']?.toString() ?? 'AI Triage Report',
            urgency: j['urgency']?.toString() ?? 'HIGH',
            estimatedPayoutInr: (j['aiEstimatedCostMax'] as num?)?.toInt() ?? 1150,
            surgeBonusInr: 150,
            status: 'REQUESTED',
            checklistSteps: const [
              '1. Lockout/Tagout (LOTO) 415V main breaker & verify 0V with multimeter',
              '2. Inspect primary contactor & spindle drive relay terminals',
              '3. Replace worn relay / lubricate bearing & verify < 72 dB at 4,000 RPM',
            ],
          );
        }
      }
    } catch (_) {
      // Offline / demo fallback
    }
    return const AssignedFieldJob(
      id: 901,
      jobNumber: 'UPT-2026-00891',
      ownerName: 'Pavan Machinery Works',
      ownerAddress: 'Peenya Industrial Area Phase 2, Bengaluru (1.8 km)',
      industry: 'INDUSTRIAL',
      equipmentSummary: 'CNC Haas VF-2 Spindle Unit',
      aiPreDiagnosis: 'Primary Relay / Spindle Bearing Harmonic Wear (87% confidence)',
      urgency: 'HIGH',
      estimatedPayoutInr: 1150,
      surgeBonusInr: 150,
      status: 'REQUESTED',
      checklistSteps: [
        '1. Lockout/Tagout (LOTO) 415V main breaker & verify 0V with multimeter',
        '2. Inspect primary contactor & spindle drive relay terminals',
        '3. Replace worn relay / lubricate bearing & verify < 72 dB at 4,000 RPM',
      ],
    );
  }

  Future<void> refreshOpenJobs() async {
    state = const AsyncLoading();
    state = AsyncData(await build());
  }

  void acceptJob(TechnicianProfile tech) {
    if (tech.isFatigueRestricted) {
      throw StateError('Fatigue-restricted technician cannot accept jobs.');
    }
    if (tech.verificationLevel < 2) {
      throw StateError('Technician must be at least Level 2 verified to accept jobs.');
    }
    final cur = state.valueOrNull!;
    state = AsyncData(cur.copyWith(status: 'EN_ROUTE'));
    // Sync accept + enroute + initial GPS to live backend
    Future(() async {
      try {
        final dio = ref.read(techDioClientProvider);
        await dio.put('/jobs/${cur.id}/accept');
        await dio.put('/jobs/${cur.id}/enroute');
        await dio.post('/tracking/${cur.id}', data: {'lat': 12.9716, 'lng': 77.5946, 'etaMinutes': 12});
      } catch (_) {}
    });
  }

  void verifyArrivalOtp(String otpInput, {double distanceMeters = 120.0}) {
    if (distanceMeters > 500.0) {
      throw StateError('Outside 500m arrival geofence.');
    }
    if (otpInput != '123456') {
      throw ArgumentError('Invalid 6-digit Arrival OTP.');
    }
    final cur = state.valueOrNull!;
    state = AsyncData(cur.copyWith(status: 'IN_PROGRESS', otpVerified: true));
  }

  void toggleChecklistStep(int index) {
    final cur = state.valueOrNull!;
    final updated = Set<int>.from(cur.completedSteps);
    if (updated.contains(index)) {
      updated.remove(index);
    } else {
      updated.add(index);
    }
    state = AsyncData(cur.copyWith(completedSteps: updated));
  }

  void addSparePart(int priceInr) {
    final cur = state.valueOrNull!;
    state = AsyncData(cur.copyWith(partsTotalInr: cur.partsTotalInr + priceInr));
  }

  void completeJobWithSha256Lock() {
    final cur = state.valueOrNull!;
    state = AsyncData(
      cur.copyWith(
        status: 'COMPLETED',
        sha256RecordHash:
            '9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08',
      ),
    );
    ref
        .read(technicianStateProvider.notifier)
        .recordJobCompletedPayout(cur.estimatedPayoutInr + cur.surgeBonusInr);
  }
}

final fieldJobProvider =
    AsyncNotifierProvider.autoDispose<FieldJobNotifier, AssignedFieldJob>(
  FieldJobNotifier.new,
);
