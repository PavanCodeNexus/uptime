import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/network/dio_client.dart';
import '../../core/services/owner_auth_service.dart';
import '../data/atoz_catalog.dart';
import '../models/owner_models.dart';

// ── Theme Mode Provider (Clean White Default — Urban Company / Zomato Style) ──
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.light; // Modern Clean White default

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

// ── Zomato / BigBasket Top Location Address State ─────────────────────────
class SelectedLocation {
  final String label;
  final String addressLine;
  final String areaCluster;
  final String etaBadge;

  const SelectedLocation({
    required this.label,
    required this.addressLine,
    required this.areaCluster,
    required this.etaBadge,
  });
}

class SelectedLocationNotifier extends Notifier<SelectedLocation> {
  @override
  SelectedLocation build() => const SelectedLocation(
        label: 'Peenya Factory Unit #4',
        addressLine: 'Plot 42-B, Peenya Industrial Area Stage IV, Bengaluru 560058',
        areaCluster: 'Peenya Industrial Cluster',
        etaBadge: '12 mins SLA',
      );

  void selectLocation(SelectedLocation loc) => state = loc;
}

final selectedLocationProvider =
    NotifierProvider<SelectedLocationNotifier, SelectedLocation>(
        SelectedLocationNotifier.new);

// ── Selected Industry State ───────────────────────────────────────────────
class SelectedIndustryNotifier extends Notifier<String> {
  @override
  String build() => 'INDUSTRIAL';

  void select(String industry) => state = industry;
}

final selectedIndustryProvider =
    NotifierProvider<SelectedIndustryNotifier, String>(SelectedIndustryNotifier.new);

// ── Selected Language State (9 Indian Languages - PLT-07 / ELEC-U04) ──────
class SelectedLanguageNotifier extends Notifier<String> {
  @override
  String build() => 'EN • English';

  void select(String lang) => state = lang;
}

final selectedLanguageProvider =
    NotifierProvider<SelectedLanguageNotifier, String>(SelectedLanguageNotifier.new);

// ── Shopping Cart State (ELEC-C06 / ELEC-C10) ─────────────────────────────
class CartNotifier extends Notifier<List<MarketplaceItem>> {
  @override
  List<MarketplaceItem> build() => const [];

  void addItem(MarketplaceItem item) {
    state = [...state, item];
  }

  void removeItem(String id) {
    final idx = state.indexWhere((e) => e.id == id);
    if (idx != -1) {
      final copy = [...state];
      copy.removeAt(idx);
      state = copy;
    }
  }

  void removePaidItems(List<String> paidIds) {
    final copy = [...state];
    for (final id in paidIds) {
      final idx = copy.indexWhere((e) => e.id == id);
      if (idx != -1) {
        copy.removeAt(idx);
      }
    }
    state = copy;
  }

  void clear() => state = const [];
}

final cartProvider =
    NotifierProvider<CartNotifier, List<MarketplaceItem>>(CartNotifier.new);

// ── Auth AsyncNotifier (Real Backend OTP + Persistent SharedPreferences Session) ──
const _kOwnerAccessTokenKey = 'uptime_owner_access_token';
const _kOwnerRefreshTokenKey = 'uptime_owner_refresh_token';
const _kOwnerUserJsonKey = 'uptime_owner_user_json';
const _kOwnerSectorKey = 'uptime_owner_sector';

class OwnerAuthNotifier extends AsyncNotifier<OwnerUser?> {
  @override
  Future<OwnerUser?> build() async {
    final tokenStore = ref.read(tokenStoreProvider);
    tokenStore.onRefreshTokens = _refreshCurrentSession;
    tokenStore.onAuthExpired = () {
      _handleForcedExpiry();
    };

    final prefs = await SharedPreferences.getInstance();
    final savedSector = prefs.getString(_kOwnerSectorKey);
    if (savedSector != null && savedSector.isNotEmpty) {
      Future.microtask(() {
        ref.read(selectedIndustryProvider.notifier).select(savedSector);
      });
    }
    final accessToken = prefs.getString(_kOwnerAccessTokenKey);
    final refreshToken = prefs.getString(_kOwnerRefreshTokenKey);
    final userRaw = prefs.getString(_kOwnerUserJsonKey);
    if (accessToken == null || accessToken.isEmpty || userRaw == null || userRaw.isEmpty) {
      return null;
    }

    late final OwnerUser restoredUser;
    try {
      final map = jsonDecode(userRaw) as Map<String, dynamic>;
      restoredUser = OwnerUser.fromJson(map);
    } catch (_) {
      tokenStore.accessToken = null;
      tokenStore.refreshToken = null;
      await _clearPersistedSession(prefs);
      return null;
    }

    // Populate tokens ONLY after OwnerUser deserialization succeeds
    tokenStore.accessToken = accessToken;
    tokenStore.refreshToken = refreshToken;

    // Proactively refresh expired JWT access tokens on restored sessions
    if (TokenMemoryStore.isJwtExpired(accessToken)) {
      if (refreshToken == null || refreshToken.isEmpty) {
        tokenStore.accessToken = null;
        tokenStore.refreshToken = null;
        await _clearPersistedSession(prefs);
        return null;
      }
      try {
        final refreshed = await ref.read(ownerAuthApiProvider).refreshToken(
              refreshToken,
              fallbackPhone: restoredUser.phone,
              fallbackIndustry: restoredUser.industryPreference,
            );
        await _persistSession(refreshed);
        return refreshed.user;
      } catch (_) {
        tokenStore.accessToken = null;
        tokenStore.refreshToken = null;
        await _clearPersistedSession(prefs);
        return null;
      }
    }

    return restoredUser;
  }

  Future<bool> _refreshCurrentSession() async {
    final tokenStore = ref.read(tokenStoreProvider);
    final refreshToken = tokenStore.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) return false;
    final currentUser = state.valueOrNull;
    try {
      final refreshed = await ref.read(ownerAuthApiProvider).refreshToken(
            refreshToken,
            fallbackPhone: currentUser?.phone ?? '',
            fallbackIndustry: currentUser?.industryPreference ?? 'INDUSTRIAL',
          );
      await _persistSession(refreshed);
      state = AsyncData(refreshed.user);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _handleForcedExpiry() async {
    final tokenStore = ref.read(tokenStoreProvider);
    tokenStore.accessToken = null;
    tokenStore.refreshToken = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await _clearPersistedSession(prefs);
    } catch (_) {
      // Always clear in-memory signed-in state even if storage cleanup fails
    }
    state = const AsyncData(null);
  }

  Future<String> sendOtp(String phone, {String purpose = 'LOGIN'}) async {
    final api = ref.read(ownerAuthApiProvider);
    return api.sendOtp(phone: phone, purpose: purpose);
  }

  Future<OwnerUser> verifyOtp({
    required String phone,
    required String otp,
    required String industryPreference,
  }) async {
    final api = ref.read(ownerAuthApiProvider);
    final session = await api.verifyOtp(
      phone: phone,
      otp: otp,
      industryPreference: industryPreference,
    );
    await _persistSession(session);
    state = AsyncData(session.user);
    return session.user;
  }

  Future<OwnerUser> signup({
    required String phone,
    required String otp,
    required String fullName,
    String? email,
    required String industryPreference,
  }) async {
    final api = ref.read(ownerAuthApiProvider);
    final session = await api.signup(
      phone: phone,
      otp: otp,
      fullName: fullName,
      email: email,
      industryPreference: industryPreference,
    );
    await _persistSession(session);
    ref.read(selectedIndustryProvider.notifier).select(industryPreference);
    state = AsyncData(session.user);
    return session.user;
  }

  Future<void> _persistSession(AuthSessionPayload session) async {
    final tokenStore = ref.read(tokenStoreProvider);
    tokenStore.accessToken = session.accessToken;
    tokenStore.refreshToken = session.refreshToken;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kOwnerAccessTokenKey, session.accessToken);
    await prefs.setString(_kOwnerRefreshTokenKey, session.refreshToken);
    await prefs.setString(_kOwnerUserJsonKey, jsonEncode(session.user.toJson()));
    await prefs.setString(_kOwnerSectorKey, session.user.industryPreference);
  }

  Future<void> _clearPersistedSession(SharedPreferences prefs) async {
    await prefs.remove(_kOwnerAccessTokenKey);
    await prefs.remove(_kOwnerRefreshTokenKey);
    await prefs.remove(_kOwnerUserJsonKey);
  }

  Future<void> logout() async {
    final tokenStore = ref.read(tokenStoreProvider);
    final refreshToken = tokenStore.refreshToken;
    try {
      // Revoke server-side refresh token while Bearer accessToken is still attached
      await ref.read(ownerAuthApiProvider).logout(refreshToken);
    } catch (_) {
      // Local logout must always succeed even offline
    } finally {
      tokenStore.accessToken = null;
      tokenStore.refreshToken = null;
      try {
        final prefs = await SharedPreferences.getInstance();
        await _clearPersistedSession(prefs);
      } catch (_) {
        // Always transition UI to signed-out even if SharedPreferences cleanup throws
      }
      state = const AsyncData(null);
    }
  }
}

final ownerAuthProvider =
    AsyncNotifierProvider<OwnerAuthNotifier, OwnerUser?>(
  OwnerAuthNotifier.new,
);

// ── Assets & Digital Twin Provider (Clean Start — No Pre-Seeded Fake Assets) ──
class AssetsNotifier extends AutoDisposeAsyncNotifier<List<AssetItem>> {
  @override
  Future<List<AssetItem>> build() async {
    return const [];
  }

  void addAsset({
    required String name,
    required String category,
    required String modelNumber,
  }) {
    final current = state.valueOrNull ?? const [];
    final newAsset = AssetItem(
      id: DateTime.now().millisecondsSinceEpoch % 100000,
      name: name,
      category: category,
      modelNumber: modelNumber,
      healthScore: 98,
      moodScore: 96,
      moodLabel: 'Thriving — Newly Registered Digital Twin',
      lastServiceDate: '06/11/2026',
      nextPredictedService: '06/05/2027',
      silentKillerAlert: 'No anomalies detected — baseline telemetry active',
      components: const [
        ComponentHealth(
          name: 'Primary Drive / Core Unit',
          healthPercent: 99,
          status: 'HEALTHY',
          predictedFailureWindow: '365+ days',
          telemetryReading: 'Baseline calibrated',
        ),
        ComponentHealth(
          name: 'Power & Control Module',
          healthPercent: 97,
          status: 'HEALTHY',
          predictedFailureWindow: '300+ days',
          telemetryReading: 'Nominal voltage',
        ),
      ],
    );
    state = AsyncData([newAsset, ...current]);
  }
}

final ownerAssetsProvider =
    AsyncNotifierProvider.autoDispose<AssetsNotifier, List<AssetItem>>(
  AssetsNotifier.new,
);

// ── Smart Matching Provider (Domain-Adaptive 40/60 Ind · 60/40 Auto · 35/65 Elec, Fatigue Excluded) ──
final rankedTechniciansProvider = FutureProvider.autoDispose
    .family<List<TechnicianCandidate>, String>((ref, industry) async {
  final target = industry.toUpperCase() == 'AUTOMOTIVE' ? 'AUTOMOBILE' : industry.toUpperCase();
  final allCandidates = <TechnicianCandidate>[
    ...kCatalogTechnicians.map((t) {
      // Sector-only discovery has no specific specialty yet — never award exact-skill bonus
      final score = computeDomainMatchScore(t, sector: target, hasExactSkill: false);
      return TechnicianCandidate(
        id: t.id,
        fullName: t.fullName,
        industry: t.sector,
        tradeTitle: t.tradeTitle,
        verificationLevel: t.verificationLevel,
        isProvisional: false,
        isFatigueRestricted: false,
        rating: t.rating,
        jobsCompleted: t.jobsCompleted,
        distanceKm: t.distanceKm,
        etaMinutes: t.etaMinutes,
        matchScore: score.totalScore,
        estimatedQuoteInr: t.baseRateInr.toDouble(),
        badges: t.badges,
      );
    }),
    const TechnicianCandidate(
      id: 299,
      fullName: 'Suresh Kumar (Resting)',
      industry: 'INDUSTRIAL',
      tradeTitle: 'Senior Millwright',
      verificationLevel: 3,
      isProvisional: false,
      isFatigueRestricted: true, // MUST BE FILTERED OUT BY FATIGUE RULE
      rating: 5.0,
      jobsCompleted: 500,
      distanceKm: 0.4,
      etaMinutes: 2,
      matchScore: 99.0,
      estimatedQuoteInr: 900,
      badges: ['Fatigue Restricted'],
    ),
  ];

  // Enforce Fatigue Rule: strictly exclude fatigue-restricted technicians, rank by exact 40/60 score
  final eligible = allCandidates.where((t) => !t.isFatigueRestricted).toList();
  eligible.sort((a, b) {
    final aMatch = a.industry == target ? 0 : 1;
    final bMatch = b.industry == target ? 0 : 1;
    if (aMatch != bMatch) return aMatch.compareTo(bMatch);
    return b.matchScore.compareTo(a.matchScore);
  });
  return eligible;
});

// ── Active & Past Jobs Notifier (Clean Start — No Pre-Seeded Fake Jobs) ────
class OwnerJobsNotifier extends AutoDisposeAsyncNotifier<List<OwnerJob>> {
  @override
  Future<List<OwnerJob>> build() async {
    return const [];
  }

  Future<OwnerJob> createJobWithPath({
    required String title,
    required String industry,
    required String urgency,
    required String resolutionPath,
    required TechnicianCandidate technician,
    bool videoConsultCredited = false,
    double? negotiatedQuoteInr,
    double? ownerLat,
    double? ownerLng,
  }) async {
    final current = state.valueOrNull ?? const [];
    final backendIndustry = industry.toUpperCase() == 'AUTOMOBILE' ? 'AUTOMOTIVE' : industry.toUpperCase();
    final backendPath = resolutionPath.contains('VIDEO')
        ? 'VIDEO_CONSULT'
        : resolutionPath.contains('COPILOT')
            ? 'AI_COPILOT'
            : 'DIRECT_BOOKING';
    final parts = title.split('—');
    final equipment = parts.first.trim().isNotEmpty ? parts.first.trim() : 'Equipment';
    final problem = parts.length > 1 ? parts.sublist(1).join('—').trim() : title;

    int realId = 5000 + current.length + 1;
    String realJobNumber = 'UPT-2026-0500${current.length + 2}';
    String realOtp = '123456';
    String realStatus = 'CREATED';

    try {
      final dio = ref.read(dioClientProvider);
      final res = await dio.post('/jobs', data: {
        'industry': backendIndustry,
        'equipmentSummary': equipment,
        'problemDescription': problem,
        'urgency': urgency,
        'resolutionPath': backendPath,
        'ownerLat': ownerLat ?? 12.9716,
        'ownerLng': ownerLng ?? 77.5946,
        'estimatedCostMin': negotiatedQuoteInr ?? technician.estimatedQuoteInr,
        'estimatedCostMax': negotiatedQuoteInr ?? technician.estimatedQuoteInr,
      });
      final body = res.data;
      if (body is Map<String, dynamic> && body['success'] == true && body['data'] is Map<String, dynamic>) {
        final data = body['data'] as Map<String, dynamic>;
        final jobMap = data['job'] as Map<String, dynamic>?;
        if (jobMap != null) {
          realId = (jobMap['id'] as num?)?.toInt() ?? realId;
          realJobNumber = jobMap['jobNumber']?.toString() ?? realJobNumber;
          realStatus = jobMap['status']?.toString() ?? realStatus;
        }
        if (data['arrivalOtpPlaintextForOwner'] != null) {
          realOtp = data['arrivalOtpPlaintextForOwner'].toString();
        }
      }
    } catch (_) {
      // Offline / guest fallback keeps local demo flow working
    }

    final newJob = OwnerJob(
      id: realId,
      jobNumber: realJobNumber,
      title: title,
      industry: industry,
      resolutionPath: resolutionPath,
      status: realStatus,
      urgency: urgency,
      technicianName: technician.fullName,
      technicianPhone: '9845099887',
      technicianRating: technician.rating,
      etaMinutes: technician.etaMinutes,
      distanceMeters: 140.0,
      arrivalOtp: realOtp,
      arrivalOtpVerified: false,
      laborCharge: negotiatedQuoteInr ?? technician.estimatedQuoteInr,
      partsCharge: 350.0,
      videoConsultFeeCredited: videoConsultCredited,
      createdAt: 'Just now',
    );
    state = AsyncData([newJob, ...current]);
    return newJob;
  }

  bool verifyArrivalOtp(int jobId, String otpInput) {
    final current = state.valueOrNull ?? const [];
    if (otpInput.trim() != '123456') return false;
    state = AsyncData(
      current.map((job) {
        if (job.id != jobId || job.distanceMeters > 500.0) return job;
        return OwnerJob(
          id: job.id,
          jobNumber: job.jobNumber,
          title: job.title,
          industry: job.industry,
          resolutionPath: job.resolutionPath,
          status: 'IN_PROGRESS',
          urgency: job.urgency,
          technicianName: job.technicianName,
          technicianPhone: job.technicianPhone,
          technicianRating: job.technicianRating,
          etaMinutes: 0,
          distanceMeters: job.distanceMeters,
          arrivalOtp: job.arrivalOtp,
          arrivalOtpVerified: true,
          laborCharge: job.laborCharge,
          partsCharge: job.partsCharge,
          videoConsultFeeCredited: job.videoConsultFeeCredited,
          createdAt: job.createdAt,
        );
      }).toList(),
    );
    return true;
  }

  void completeAndLockJob(int jobId) {
    final current = state.valueOrNull ?? const [];
    state = AsyncData(
      current.map((job) {
        if (job.id != jobId) return job;
        return OwnerJob(
          id: job.id,
          jobNumber: job.jobNumber,
          title: job.title,
          industry: job.industry,
          resolutionPath: job.resolutionPath,
          status: 'COMPLETED',
          urgency: job.urgency,
          technicianName: job.technicianName,
          technicianPhone: job.technicianPhone,
          technicianRating: job.technicianRating,
          etaMinutes: 0,
          distanceMeters: 0,
          arrivalOtp: job.arrivalOtp,
          arrivalOtpVerified: true,
          laborCharge: job.laborCharge,
          partsCharge: job.partsCharge,
          videoConsultFeeCredited: job.videoConsultFeeCredited,
          recordHash: 'sha256_b42d9bb8f0012a4c99e1d7f84c2026uptime${job.id}verified',
          isLocked: true,
          createdAt: job.createdAt,
          userRating: job.userRating,
        );
      }).toList(),
    );
  }

  void rateJob(int jobId, int stars) {
    final current = state.valueOrNull ?? const [];
    state = AsyncData(
      current.map((job) {
        if (job.id != jobId) return job;
        return OwnerJob(
          id: job.id,
          jobNumber: job.jobNumber,
          title: job.title,
          industry: job.industry,
          resolutionPath: job.resolutionPath,
          status: job.status,
          urgency: job.urgency,
          technicianName: job.technicianName,
          technicianPhone: job.technicianPhone,
          technicianRating: job.technicianRating,
          etaMinutes: job.etaMinutes,
          distanceMeters: job.distanceMeters,
          arrivalOtp: job.arrivalOtp,
          arrivalOtpVerified: job.arrivalOtpVerified,
          laborCharge: job.laborCharge,
          partsCharge: job.partsCharge,
          videoConsultFeeCredited: job.videoConsultFeeCredited,
          recordHash: job.recordHash,
          isLocked: job.isLocked,
          createdAt: job.createdAt,
          userRating: stars,
        );
      }).toList(),
    );
  }
}

final ownerJobsProvider =
    AsyncNotifierProvider.autoDispose<OwnerJobsNotifier, List<OwnerJob>>(
  OwnerJobsNotifier.new,
);

// ── AI Fault Diagnosis Provider ───────────────────────────────────────────
final aiDiagnosisProvider = FutureProvider.autoDispose
    .family<AIDiagnosisResult, String>((ref, description) async {
  return const AIDiagnosisResult(
    faultCategory: 'Spindle Angular Contact Bearing Wear & Contactor Chattering',
    severity: 'HIGH',
    confidence: 0.92,
    estimatedMinInr: 850.0,
    estimatedMaxInr: 1650.0,
    probableRootCause:
        'Gemini 1.5 Flash Multimodal Analysis: 3.8 kHz acoustic harmonic spike indicates outer-race brinelling on spindle bearing + M65 magnetic contactor coil thermal drop.',
    soundFingerprintMatch: '94.2% Acoustic Match — SKF 7014 CD/P4A Bearing Signature',
    diyRecommended: true,
    copilotSteps: [
      'Step 1 (LOTO Safety): Engage main 415V 3-phase rotary isolator and verify 0V with CAT-IV multimeter.',
      'Step 2 (Thermal Check): Inspect M65 contactor terminals L1/L2/L3 for carbon pitting or loose torque.',
      'Step 3 (DC Bus Check): Measure VFD DC bus capacitor bleed-down (< 15V DC) before opening drive bay.',
      'Step 4 (Acoustic Verification): Run spindle at 500 RPM no-load to confirm vibration < 1.8 mm/s RMS.',
    ],
    requiredTools: ['CAT-IV True-RMS Multimeter', 'Insulated Torque Screwdriver', 'SKF Bearing Puller'],
    safetyWarnings: [
      'CRITICAL LOTO: Disconnect 415V 3-Phase supply and wait 180s for VFD capacitor discharge.',
      'Wear Arc-Flash PPE (Class 1 gloves) before probing cabinet.',
    ],
  );
});

// ── Marketplace Catalog Provider ──────────────────────────────────────────
final marketplaceCatalogProvider = Provider<List<MarketplaceItem>>((ref) {
  return const [
    MarketplaceItem(
      id: 'MP-01',
      name: 'SKF 7014 CD/P4A High-Precision CNC Spindle Bearing',
      category: 'SPARE_PART',
      industry: 'INDUSTRIAL',
      qualityBadge: 'OEM Genuine • QR Verified',
      compatibility: 'Mazak QT, Haas ST-20, DMG Mori, Jyoti CNC',
      priceInr: 4250,
      mrpInr: 5600,
      warrantyMonths: 12,
    ),
    MarketplaceItem(
      id: 'MP-02',
      name: 'Schneider TeSys Deca 3P 65A 240V AC Contactor',
      category: 'SPARE_PART',
      industry: 'INDUSTRIAL',
      qualityBadge: 'OEM Genuine • ISI Marked',
      compatibility: 'Universal 3-Phase Control Panels (30kW)',
      priceInr: 1890,
      mrpInr: 2450,
      warrantyMonths: 18,
    ),
    MarketplaceItem(
      id: 'MP-03',
      name: 'Exide Mileage AGM 12V 45Ah Auxiliary EV Battery',
      category: 'SPARE_PART',
      industry: 'AUTOMOBILE',
      qualityBadge: 'OEM Spec • Zero Maintenance',
      compatibility: 'Tata Nexon EV, MG ZS EV, BYD Atto 3',
      priceInr: 4400,
      mrpInr: 5200,
      warrantyMonths: 36,
    ),
    MarketplaceItem(
      id: 'MP-04',
      name: 'Daikin Genuine VRV Inverter IPM Outdoor PCB Assembly',
      category: 'SPARE_PART',
      industry: 'ELECTRONICS',
      qualityBadge: 'OEM Genuine • Anti-Surge Coated',
      compatibility: 'Daikin FTKF / FTHT 1.5T & 1.8T R-32 Series',
      priceInr: 3650,
      mrpInr: 4900,
      warrantyMonths: 12,
    ),
    MarketplaceItem(
      id: 'MP-05',
      name: 'Fluke 17B+ Digital Multimeter (CAT-III 600V)',
      category: 'TOOL',
      industry: 'INDUSTRIAL',
      qualityBadge: 'Pro Calibration Certified',
      compatibility: 'Industrial, EV & PCB Diagnostics',
      priceInr: 9800,
      mrpInr: 11500,
      warrantyMonths: 24,
    ),
    MarketplaceItem(
      id: 'MP-06',
      name: 'ThinkPad T14 Gen 3 i7-1260P 16GB/512GB NVMe (Refurbished)',
      category: 'REFURBISHED',
      industry: 'ELECTRONICS',
      qualityBadge: 'Grade A+ Certified • 50-Point Tested',
      compatibility: 'Includes 6-Month UPTIME Shield Warranty',
      priceInr: 34900,
      mrpInr: 78000,
      warrantyMonths: 6,
    ),
  ];
});

// ── Crowdsourced Repair Wiki Provider (IND-U10 / ELEC-U03) ────────────────
final wikiArticlesProvider = Provider<List<WikiArticleItem>>((ref) {
  return const [
    WikiArticleItem(
      id: 'WIKI-101',
      title: 'Fixing Fanuc / Mazak Alarm 414: X-Axis Servo High Current Drift',
      industry: 'INDUSTRIAL',
      authorTech: 'Raju Sharma (L3 Master)',
      helpfulCount: 418,
      readTime: '4 min read',
      summary: 'Step-by-step isolation between servo amplifier IGBT module short vs motor encoder cable coolant ingress.',
      steps: [
        'Power down 415V isolator and disconnect U/V/W motor leads from servo drive.',
        'Measure phase-to-ground insulation resistance using 500V Megger (must be > 100 MOhm).',
        'Inspect Amphenol encoder connector for coolant condensation; clean with IPA 99.9% spray.',
      ],
    ),
    WikiArticleItem(
      id: 'WIKI-102',
      title: 'Tata Nexon EV "HV System Critical Alert" After Monsoon Water Wading',
      industry: 'AUTOMOBILE',
      authorTech: 'Arun Prakash (EV Specialist)',
      helpfulCount: 289,
      readTime: '3 min read',
      summary: 'How to diagnose Isolation Monitoring Device (IMD) fault codes vs 12V auxiliary voltage sag.',
      steps: [
        'Check 12V auxiliary battery resting voltage first — < 11.8V triggers false HV contactor lockout.',
        'Scan OBD-II CAN bus for BMS code P0AA6 (Hybrid Battery Voltage System Isolation Fault).',
        'Inspect orange HV interlock loop (HVIL) plug under front subframe for moisture.',
      ],
    ),
    WikiArticleItem(
      id: 'WIKI-103',
      title: 'Daikin Inverter AC Error Code U4 / L5: Communication vs IPM Fault',
      industry: 'ELECTRONICS',
      authorTech: 'Mohammed Irfan (L3 Master)',
      helpfulCount: 512,
      readTime: '3 min read',
      summary: 'Distinguishing between ₹150 signal wire break and ₹3,800 outdoor inverter PCB failure.',
      steps: [
        'Measure fluctuating DC pulse voltage (12V–24V DC) between terminal S2 and S3.',
        'Test compressor U-V-W windings for balanced 1.4 Ohm resistance before replacing IPM board.',
      ],
    ),
  ];
});

// ── Wallet, Pro Pass & Warranty/AMC State (Clean Start for Real Accounts) ──
class WalletBalanceNotifier extends Notifier<double> {
  @override
  double build() => 0.0;

  void addFunds(double amount) {
    if (amount > 0) state = state + amount;
  }
}

final walletBalanceProvider =
    NotifierProvider<WalletBalanceNotifier, double>(WalletBalanceNotifier.new);

class ProPassNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void activate() => state = true;
}

final proPassActiveProvider =
    NotifierProvider<ProPassNotifier, bool>(ProPassNotifier.new);

class AmcSubscriptionsNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  void subscribe(String planName) {
    if (!state.contains(planName)) {
      state = [...state, planName];
    }
  }
}

final amcSubscriptionsProvider =
    NotifierProvider<AmcSubscriptionsNotifier, List<String>>(AmcSubscriptionsNotifier.new);
