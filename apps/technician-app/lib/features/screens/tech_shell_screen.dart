import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app.dart';
import '../../core/config/app_config.dart';
import '../../core/config/theme.dart';
import '../../core/services/tech_auth_service.dart';
import '../../core/utils/kyc_and_fatigue_validators.dart';
import '../../shared/widgets/uptime_brand_logo.dart';
import '../data/atoz_catalog.dart';
import '../models/tech_models.dart';
import '../providers/tech_providers.dart';

class _FieldJob {
  final String id;
  final String plantName;
  final String gateAddress;
  final String asset;
  final String aiBrief;
  final double distanceKm;
  final int payoutInr;
  final String arrivalOtp;
  String status; // INCOMING -> ACCEPTED -> ARRIVED -> IN_PROGRESS -> COMPLETED
  bool lotoIsolated;
  bool lotoTagged;
  bool lotoZeroEnergy;

  _FieldJob({
    required this.id,
    required this.plantName,
    required this.gateAddress,
    required this.asset,
    required this.aiBrief,
    required this.distanceKm,
    required this.payoutInr,
    required this.arrivalOtp,
    this.status = 'INCOMING',
    this.lotoIsolated = false,
    this.lotoTagged = false,
    this.lotoZeroEnergy = false,
  });
}

class TechRootScreen extends ConsumerStatefulWidget {
  const TechRootScreen({super.key});

  @override
  ConsumerState<TechRootScreen> createState() => _TechRootScreenState();
}

class _TechRootScreenState extends ConsumerState<TechRootScreen> {
  // Auth state (first visit only; returning users restore automatically from SharedPreferences)
  bool _isRegisterMode = false;
  bool _otpSent = false;
  bool _sendingOtp = false;
  bool _verifyingOtp = false;
  bool _acceptedTerms = false;
  final _regNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _tradeSearchCtrl = TextEditingController();
  String _regSector = 'INDUSTRIAL';
  String _regSpecialtyTitle = 'CNC Operator / Technician';
  String _tradeSearchQuery = '';
  String? _authError;
  String? _authInfo;

  // Workstation HUD state
  int _tabIndex = 0;
  bool _online = true;
  bool _fatigueLocked = false;
  double _shiftHours = 4.5;
  int _consecutiveJobs = 2;
  int _availableBalanceInr = 8420;
  int _todayEarningsInr = 2450;
  double _serviceRadiusKm = 14;

  final _arrivalOtpCtrl = TextEditingController();
  String? _otpWorkError;

  // KYC & Badges state
  final _docNumCtrl = TextEditingController();
  final _docIssuerCtrl = TextEditingController();
  String _selectedTrade = 'HV_ELECTRICIAN';
  String _selectedTrack = 'LICENSED_TRACK_A';
  bool _selfieLivenessVerified = true;
  bool _upiPennyDropVerified = true;
  String? _kycError;
  String? _kycSuccess;

  static const _baseZones = [
    TechBaseZoneLocation(
      label: 'Peenya Industrial Cluster #4',
      addressLine: 'Stage IV, Peenya Industrial Area, Bengaluru 560058',
      radarBadge: '14 km Radar • 4 High-Payout Jobs',
    ),
    TechBaseZoneLocation(
      label: 'Whitefield EV & Tech Corridor',
      addressLine: 'EPIP Zone Phase 2, Whitefield, Bengaluru 560066',
      radarBadge: '16 km Radar • 6 EV / HVAC Calls',
    ),
    TechBaseZoneLocation(
      label: 'Bommasandra Precision Hub',
      addressLine: 'Jigani Link Road, Bommasandra, Bengaluru 560099',
      radarBadge: '12 km Radar • 3 CNC / UPS Jobs',
    ),
  ];

  final List<Map<String, String>> _notifications = [
    {
      'title': 'Emergency Dispatch Match • JOB-9948',
      'body': 'Apex Precision Tools (2.3 km) — Mazak CNC Spindle fault. Payout ₹1,450.',
      'time': '2m ago',
    },
    {
      'title': 'DigiLocker e-KYC Active (DPDP Masked)',
      'body': 'Masked Aadhaar XXXX-XXXX-4829 & NCVT trade verified.',
      'time': '1h ago',
    },
    {
      'title': 'Instant IMPS Settled',
      'body': '₹2,450 credited via Razorpay Escrow to linked UPI.',
      'time': 'Today',
    },
  ];

  final List<_FieldJob> _jobs = [
    _FieldJob(
      id: 'JOB-9948',
      plantName: 'Apex Precision Tools',
      gateAddress: 'Gate 2, Bay 4 • Peenya Phase 2',
      asset: 'Siemens Sinumerik 828D CNC',
      aiBrief: 'F30002 DC Link Overvoltage. Carry Fluke 87V multimeter & 47Ω braking resistor.',
      distanceKm: 2.3,
      payoutInr: 1450,
      arrivalOtp: '482910',
      status: 'INCOMING',
    ),
    _FieldJob(
      id: 'JOB-9932',
      plantName: 'Deccan Semiconductor Fab',
      gateAddress: 'Utility Block C • Bommasandra',
      asset: 'APC Galaxy 250kVA 3-Phase UPS',
      aiBrief: 'Rectifier cooling blower fault & bypass warning.',
      distanceKm: 4.1,
      payoutInr: 1850,
      arrivalOtp: '610482',
      status: 'ACCEPTED',
    ),
  ];

  final List<Map<String, String>> _ledger = [
    {'id': 'TX-8821', 'title': 'Escrow Settlement — Sri Lakshmi CNC', 'amt': '+₹1,650'},
    {'id': 'TX-8814', 'title': 'Escrow Settlement — Whitefield EV Hub', 'amt': '+₹800'},
    {'id': 'TX-8802', 'title': 'Instant IMPS Payout to UPI', 'amt': '-₹4,500'},
  ];

  final List<Map<String, String>> _docs = [
    {'type': 'UIDAI DigiLocker e-KYC', 'num': 'XXXX-XXXX-4829', 'status': 'VERIFIED'},
    {'type': 'NCVT / CEA 415V Permit', 'num': 'CEA-KA-2024-9182', 'status': 'VERIFIED'},
  ];

  @override
  void dispose() {
    _regNameCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _tradeSearchCtrl.dispose();
    _arrivalOtpCtrl.dispose();
    _docNumCtrl.dispose();
    _docIssuerCtrl.dispose();
    super.dispose();
  }

  _FieldJob? get _activeJob => _jobs
      .where((j) => j.status == 'ACCEPTED' || j.status == 'ARRIVED' || j.status == 'IN_PROGRESS')
      .firstOrNull;

  void _openTechLegalDialog({required bool privacy}) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          privacy ? 'Specialist Privacy Policy (DPDP Act 2023)' : 'UPTIME Specialist Terms & Conditions',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
        content: SingleChildScrollView(
          child: Text(
            privacy
                ? 'UPTIME complies with India\'s DPDP Act 2023:\n\n'
                    '1. Full 12-digit Aadhaar numbers are strictly blocked and never stored (only masked last-4 digits XXXX-XXXX-4829).\n'
                    '2. Live GPS coordinates are used only while ONLINE for domain-adaptive 40/60 (Industrial), 60/40 (Automobile), and 35/65 (Electronics) dispatch matching and 500m arrival geofence checks.'
                : 'By signing in or registering as an UPTIME Field Specialist, you agree to:\n\n'
                    '1. 88% Instant IMPS Payouts via Razorpay Escrow (12% platform fee + applicable 1% TDS).\n'
                    '2. Mandatory 415V LOTO safety verification and statutory licenses for regulated HV / Boiler / EV trades.\n'
                    '3. ISO 45001 Fatigue Rest Lock: automatic 8-hour rest after 10 shift hours or 6 consecutive jobs.\n'
                    '4. 30-Day workmanship warranty & tamper-locked SHA-256 job completion records.',
            style: const TextStyle(fontSize: 13, height: 1.45, color: UptimeTheme.gray700),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _acceptedTerms = true;
                if (_authError != null && _authError!.contains('Terms')) _authError = null;
              });
              Navigator.pop(ctx);
            },
            child: const Text('I Agree'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSendOtp() async {
    setState(() {
      _authError = null;
      _authInfo = null;
    });
    if (!_acceptedTerms) {
      setState(() => _authError = 'Please accept the Specialist Terms & Conditions and Privacy Policy to continue.');
      return;
    }
    if (_isRegisterMode && _regNameCtrl.text.trim().length < 2) {
      setState(() => _authError = 'Enter your full name to register as a specialist.');
      return;
    }
    final phone = _phoneCtrl.text.trim();
    if (!LiveTechAuthApi.isValidIndianMobile(phone)) {
      setState(() => _authError = 'Enter a valid 10-digit Indian mobile number (starts with 6-9).');
      return;
    }
    setState(() => _sendingOtp = true);
    try {
      final msg = await ref.read(technicianStateProvider.notifier).sendOtp(
            phone,
            purpose: _isRegisterMode ? 'SIGNUP' : 'LOGIN',
          );
      if (!mounted) return;
      setState(() {
        _otpSent = true;
        _authInfo = '$msg. Enter the 6-digit OTP sent to +91 ${LiveTechAuthApi.normalizePhone(phone)}.';
      });
    } on TechAuthApiException catch (e) {
      if (!mounted) return;
      setState(() => _authError = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _authError = 'Unable to reach UPTIME server to send OTP.');
    } finally {
      if (mounted) setState(() => _sendingOtp = false);
    }
  }

  Future<void> _handleVerifyOtp() async {
    setState(() => _authError = null);
    final phone = _phoneCtrl.text.trim();
    final otp = _otpCtrl.text.trim();
    if (!_otpSent) {
      setState(() => _authError = 'Tap Send OTP first before verifying.');
      return;
    }
    if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
      setState(() => _authError = 'Enter the exact 6-digit OTP sent to your mobile.');
      return;
    }
    if (_isRegisterMode && _regNameCtrl.text.trim().length < 2) {
      setState(() => _authError = 'Enter your full name to register.');
      return;
    }
    setState(() => _verifyingOtp = true);
    try {
      final notifier = ref.read(technicianStateProvider.notifier);
      if (_isRegisterMode) {
        await notifier.signupWithOtp(
          phone: phone,
          otp: otp,
          fullName: _regNameCtrl.text.trim(),
          industryPreference: _regSector,
          selectedSpecialty: _regSpecialtyTitle,
        );
      } else {
        await notifier.loginWithOtp(
          phone,
          otp,
          industryPreference: _regSector,
        );
      }
      if (!mounted) return;
      _otpCtrl.clear();
      setState(() {
        _otpSent = false;
        _authError = null;
        _authInfo = null;
      });
    } on TechAuthApiException catch (e) {
      if (!mounted) return;
      setState(() => _authError = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _authError = 'Verification failed. Check your OTP and try again.');
    } finally {
      if (mounted) setState(() => _verifyingOtp = false);
    }
  }

  bool _isFatigueLocked(TechnicianProfile profile) => profile.isFatigueRestricted || _fatigueLocked;

  bool _isDutyOnline(TechnicianProfile profile) => !_isFatigueLocked(profile) && _online;

  void _acceptJob(_FieldJob job, TechnicianProfile profile) {
    if (_isFatigueLocked(profile)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mandatory ISO 45001 rest active. Cannot accept new jobs.'),
          backgroundColor: UptimeTheme.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() {
      job.status = 'ACCEPTED';
      _tabIndex = 1;
    });
  }

  void _declineJob(_FieldJob job) {
    setState(() => _jobs.remove(job));
  }

  void _completeJob(_FieldJob job) {
    setState(() {
      job.status = 'COMPLETED';
      _availableBalanceInr += job.payoutInr;
      _todayEarningsInr += job.payoutInr;
      _shiftHours = (_shiftHours + 1.5).clamp(0, 12);
      _consecutiveJobs += 1;
      if (_consecutiveJobs >= 6 || _shiftHours >= 10.0) {
        _fatigueLocked = true;
        _online = false;
      }
      _ledger.insert(0, {
        'id': 'TX-${8900 + _ledger.length}',
        'title': 'Escrow Settlement — ${job.plantName}',
        'amt': '+₹${job.payoutInr}',
      });
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Handover sealed • ₹${job.payoutInr} credited to IMPS balance!'),
        backgroundColor: UptimeTheme.teal600,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _submitKyc() {
    setState(() {
      _kycError = null;
      _kycSuccess = null;
    });
    final num = _docNumCtrl.text.trim();
    if (num.isEmpty) {
      setState(() => _kycError = 'Enter a masked document or permit number.');
      return;
    }
    if (KycAndFatigueValidators.containsFullAadhaarNumber(num)) {
      setState(() => _kycError = 'DPDP Act 2023 Guard: Full 12-digit Aadhaar numbers are blocked. Mask first 8 digits.');
      return;
    }
    try {
      KycAndFatigueValidators.validateTradeTrackSelection(
        tradeCode: _selectedTrade,
        verificationTrack: _selectedTrack,
      );
    } on ArgumentError catch (e) {
      setState(() => _kycError = e.message.toString());
      return;
    }
    setState(() {
      _docs.insert(0, {'type': _selectedTrade, 'num': num, 'status': 'PENDING_REVIEW'});
      _docNumCtrl.clear();
      _docIssuerCtrl.clear();
      _kycSuccess = 'Document queued for 48h Admin KYC review.';
    });
  }

  void _openZonePicker() {
    final current = ref.read(techBaseZoneProvider);
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Dispatch Base Zone', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            ..._baseZones.map((zone) {
              final active = zone.label == current.label;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    ref.read(techBaseZoneProvider.notifier).selectZone(zone);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: active ? UptimeTheme.teal50 : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: active ? UptimeTheme.teal600 : UptimeTheme.gray200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(zone.label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        Text(zone.addressLine, style: const TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
                        const SizedBox(height: 4),
                        Text(zone.radarBadge,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: UptimeTheme.teal700)),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _openNotificationsSheet() {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Dispatch Alerts & Payouts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            ..._notifications.map((n) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: UptimeTheme.teal50,
                    child: Icon(Icons.notifications_active_rounded, color: UptimeTheme.teal600, size: 20),
                  ),
                  title: Text(n['title']!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                  subtitle: Text(n['body']!, style: const TextStyle(fontSize: 12)),
                  trailing: Text(n['time']!, style: const TextStyle(fontSize: 10, color: UptimeTheme.gray500)),
                )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final techAsync = ref.watch(technicianStateProvider);

    return techAsync.when(
      loading: () => const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              UptimeBrandLogo(size: 64),
              SizedBox(height: 16),
              CircularProgressIndicator(color: UptimeTheme.teal600),
              SizedBox(height: 12),
              Text('Loading Specialist Workstation...',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: UptimeTheme.gray500)),
            ],
          ),
        ),
      ),
      error: (_, __) => _buildAuthScreen(),
      data: (profile) {
        if (profile == null) {
          return _buildAuthScreen();
        }
        return _buildWorkstationShell(profile);
      },
    );
  }

  // ── FIRST-VISIT REGISTER / SIGN IN SCREEN (Real Render OTP Auth) ─────────
  Widget _buildAuthScreen() {
    return Scaffold(
      backgroundColor: UptimeTheme.gray50,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: UptimeTheme.gray200),
                  boxShadow: const [
                    BoxShadow(color: Color(0x0A0F172A), blurRadius: 24, offset: Offset(0, 8)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const UptimeBrandLogo(size: 52),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text('UPTIME',
                                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: UptimeTheme.teal50,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: UptimeTheme.teal100),
                                    ),
                                    child: const Text('SPECIALIST',
                                        style: TextStyle(
                                            fontSize: 10, fontWeight: FontWeight.w900, color: UptimeTheme.teal700)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              const Text('Certified Field Workstation • Downtime ends here.',
                                  style: TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'UPTIME Technician Portal',
                      style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: UptimeTheme.dark),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Register or sign in once with real SMS OTP. Returning specialists open directly into Duty HUD.',
                      style: TextStyle(fontSize: 12, color: UptimeTheme.gray500, height: 1.4),
                    ),
                    const SizedBox(height: 16),

                    // Sign In / Register Specialist Switcher
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: UptimeTheme.gray100,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => setState(() {
                                _isRegisterMode = false;
                                _otpSent = false;
                                _otpCtrl.clear();
                                _authError = null;
                                _authInfo = null;
                              }),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: !_isRegisterMode ? Colors.white : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: Text('Sign In',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: !_isRegisterMode ? UptimeTheme.teal700 : UptimeTheme.gray500,
                                    )),
                              ),
                            ),
                          ),
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => setState(() {
                                _isRegisterMode = true;
                                _otpSent = false;
                                _otpCtrl.clear();
                                _authError = null;
                                _authInfo = null;
                              }),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: _isRegisterMode ? Colors.white : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: Text('Register Specialist',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: _isRegisterMode ? UptimeTheme.teal700 : UptimeTheme.gray500,
                                    )),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (_isRegisterMode) ...[
                      TextField(
                        controller: _regNameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Full Name (as per Aadhaar / NCVT)',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text('SELECT YOUR TRADE SPECIALTY',
                          style: TextStyle(
                              fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.7, color: UptimeTheme.gray500)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _TradeSelectChip(
                            label: 'Industrial',
                            icon: Icons.precision_manufacturing_rounded,
                            selected: _regSector == 'INDUSTRIAL',
                            accent: UptimeTheme.industrial,
                            onTap: () => setState(() => _regSector = 'INDUSTRIAL'),
                          ),
                          const SizedBox(width: 8),
                          _TradeSelectChip(
                            label: 'Automobile',
                            icon: Icons.directions_car_filled_rounded,
                            selected: _regSector == 'AUTOMOBILE',
                            accent: UptimeTheme.automobile,
                            onTap: () => setState(() => _regSector = 'AUTOMOBILE'),
                          ),
                          const SizedBox(width: 8),
                          _TradeSelectChip(
                            label: 'Electronics',
                            icon: Icons.memory_rounded,
                            selected: _regSector == 'ELECTRONICS',
                            accent: UptimeTheme.electronics,
                            onTap: () => setState(() => _regSector = 'ELECTRONICS'),
                          ),
                          const SizedBox(width: 8),
                          _TradeSelectChip(
                            label: 'All Three',
                            icon: Icons.all_inclusive_rounded,
                            selected: _regSector == 'ALL',
                            accent: UptimeTheme.teal700,
                            onTap: () => setState(() => _regSector = 'ALL'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _tradeSearchCtrl,
                        onChanged: (v) => setState(() => _tradeSearchQuery = v),
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: 'A–Z Trade Specialty ($_regSpecialtyTitle)',
                          hintText: 'Search 233 trades (Boiler, CNC, EV, AC, Laptop)...',
                          prefixIcon: const Icon(Icons.search_rounded, size: 18),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: searchAtoZSpecialties(_tradeSearchQuery, sector: _regSector, limit: 6)
                            .map((s) => ChoiceChip(
                                  label: Text(s.title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                                  selected: _regSpecialtyTitle == s.title,
                                  selectedColor: UptimeTheme.teal100,
                                  onSelected: (_) => setState(() => _regSpecialtyTitle = s.title),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                    ],

                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: const InputDecoration(
                        labelText: '10-Digit Mobile Number',
                        prefixText: '+91 ',
                        counterText: '',
                        prefixIcon: Icon(Icons.phone_android_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (!_otpSent) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: UptimeTheme.gray50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: UptimeTheme.gray200),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Checkbox(
                              key: const Key('tech_terms_checkbox'),
                              value: _acceptedTerms,
                              activeColor: UptimeTheme.teal600,
                              visualDensity: VisualDensity.compact,
                              onChanged: (v) => setState(() {
                                _acceptedTerms = v ?? false;
                                if (_acceptedTerms && _authError != null && _authError!.contains('Terms')) {
                                  _authError = null;
                                }
                              }),
                            ),
                            Expanded(
                              child: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const Text('I agree to ', style: TextStyle(fontSize: 11, color: UptimeTheme.gray700)),
                                  InkWell(
                                    onTap: () => _openTechLegalDialog(privacy: false),
                                    child: const Text(
                                      'Terms & Conditions',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: UptimeTheme.teal700,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                  const Text(' & ', style: TextStyle(fontSize: 11, color: UptimeTheme.gray700)),
                                  InkWell(
                                    onTap: () => _openTechLegalDialog(privacy: true),
                                    child: const Text(
                                      'Privacy Policy',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: UptimeTheme.teal700,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                  const Text(' (LOTO & DPDP)', style: TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _sendingOtp ? null : _handleSendOtp,
                          child: _sendingOtp
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                                )
                              : const Text('Send OTP'),
                        ),
                      ),
                    ] else ...[
                      TextField(
                        controller: _otpCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: InputDecoration(
                          labelText: '6-Digit SMS OTP',
                          counterText: '',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: TextButton(
                            onPressed: _sendingOtp ? null : _handleSendOtp,
                            child: const Text('Resend', style: TextStyle(fontWeight: FontWeight.w800)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _verifyingOtp ? null : _handleVerifyOtp,
                          child: _verifyingOtp
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                                )
                              : Text(_isRegisterMode
                                  ? 'Verify OTP & Register Specialist'
                                  : 'Verify OTP & Enter Field App'),
                        ),
                      ),
                    ],

                    if (_authInfo != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: UptimeTheme.teal50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: UptimeTheme.teal100),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_outline_rounded, color: UptimeTheme.teal600, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(_authInfo!,
                                  style: const TextStyle(
                                      fontSize: 12, fontWeight: FontWeight.w600, color: UptimeTheme.teal900)),
                            ),
                          ],
                        ),
                      ),
                    ],

                    if (_authError != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline_rounded, color: UptimeTheme.danger, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(_authError!,
                                  style: const TextStyle(
                                      fontSize: 12, fontWeight: FontWeight.w700, color: UptimeTheme.danger)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── FIELD WORKSTATION SHELL (Matching design-system/technician-app.html) ──
  Widget _buildWorkstationShell(TechnicianProfile profile) {
    final baseZone = ref.watch(techBaseZoneProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? UptimeTheme.darkSurface : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 66,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: isDark ? const Color(0xFF334155) : UptimeTheme.gray200),
        ),
        titleSpacing: 14,
        title: InkWell(
          onTap: _openZonePicker,
          borderRadius: BorderRadius.circular(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: UptimeTheme.teal600,
                child: Text(
                  profile.fullName.trim().isNotEmpty ? profile.fullName.trim()[0].toUpperCase() : 'T',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            profile.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: UptimeTheme.teal50,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: UptimeTheme.teal100),
                          ),
                          child: Text(profile.levelBadge,
                              style: const TextStyle(
                                  fontSize: 10, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            baseZone.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: UptimeTheme.gray500),
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: UptimeTheme.teal600),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Dispatch Notifications',
            icon: Badge.count(
              count: _notifications.length,
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: _openNotificationsSheet,
          ),
          IconButton(
            tooltip: 'Toggle Light / Dark Field Mode',
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () => ref.read(techThemeModeProvider.notifier).toggle(),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Builder(
                builder: (_) {
                  final fatigued = _isFatigueLocked(profile);
                  final isOnline = _isDutyOnline(profile);
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: fatigued
                          ? UptimeTheme.danger
                          : (isOnline ? UptimeTheme.teal600 : UptimeTheme.gray500),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      fatigued ? 'REST' : (isOnline ? 'ONLINE' : 'OFF'),
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildDutyTab(profile, baseZone),
          _buildJobsTab(),
          _buildEarningsTab(profile),
          _buildKycTab(profile),
          _buildAccountTab(profile, baseZone),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        backgroundColor: isDark ? UptimeTheme.darkSurface : Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: UptimeTheme.teal100,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.radar_outlined),
            selectedIcon: Icon(Icons.radar_rounded, color: UptimeTheme.teal700),
            label: 'Duty',
          ),
          NavigationDestination(
            icon: Icon(Icons.build_circle_outlined),
            selectedIcon: Icon(Icons.build_circle_rounded, color: UptimeTheme.teal700),
            label: 'Jobs',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded, color: UptimeTheme.teal700),
            label: 'Earnings',
          ),
          NavigationDestination(
            icon: Icon(Icons.verified_user_outlined),
            selectedIcon: Icon(Icons.verified_user_rounded, color: UptimeTheme.teal700),
            label: 'KYC',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: UptimeTheme.teal700),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  // ── TAB 0: FIELD WORKSTATION COMMAND HUD (T06) ───────────────────────────
  Widget _buildDutyTab(TechnicianProfile profile, TechBaseZoneLocation baseZone) {
    final incomingJobs = _jobs.where((j) => j.status == 'INCOMING').toList();
    final fatigued = _isFatigueLocked(profile);
    final isOnline = _isDutyOnline(profile);
    final shiftHours = profile.hoursWorkedToday > _shiftHours ? profile.hoursWorkedToday : _shiftHours;
    final consecutiveJobs = profile.consecutiveJobsCount > _consecutiveJobs ? profile.consecutiveJobsCount : _consecutiveJobs;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        Text(
          'Good morning, ${profile.fullName}!',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 2),
        Text(
          '${profile.industryType} Specialist • ${profile.selectedTradeCode} • ${baseZone.radarBadge}',
          style: const TextStyle(fontSize: 12, color: UptimeTheme.gray500),
        ),
        const SizedBox(height: 14),

        // Giant Glove-Friendly ONLINE/OFFLINE Duty Card (matching T06)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: fatigued
                ? const Color(0xFFFEF2F2)
                : (isOnline ? UptimeTheme.teal50 : UptimeTheme.gray100),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: fatigued
                  ? UptimeTheme.danger
                  : (isOnline ? UptimeTheme.teal600 : UptimeTheme.gray300),
              width: 1.6,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: fatigued
                          ? UptimeTheme.danger
                          : (isOnline ? UptimeTheme.teal600 : UptimeTheme.gray500),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.power_settings_new_rounded, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DUTY STATUS',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: fatigued ? UptimeTheme.danger : UptimeTheme.teal700,
                          ),
                        ),
                        Text(
                          fatigued
                              ? 'MANDATORY REST LOCK'
                              : (isOnline ? 'ONLINE & AVAILABLE' : 'OFFLINE (RESTING)'),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: UptimeTheme.dark),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: fatigued
                          ? UptimeTheme.gray500
                          : (isOnline ? UptimeTheme.teal600 : UptimeTheme.dark),
                      minimumSize: const Size(96, 42),
                    ),
                    onPressed: fatigued
                        ? null
                        : () => setState(() => _online = !_online),
                    child: Text(isOnline ? 'Go Offline' : 'Go Online', style: const TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: UptimeTheme.teal100),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Radar Active: ${_serviceRadiusKm.round()} km radius',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: UptimeTheme.teal900)),
                  Text('Shift: ${shiftHours.toStringAsFixed(1)}h / 10h • $consecutiveJobs/6 jobs',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: UptimeTheme.gray700)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Today's Earnings & Performance KPI Cards (matching T06)
        Row(
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() => _tabIndex = 2),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: UptimeTheme.gray200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("TODAY'S EARNINGS",
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: UptimeTheme.gray500)),
                      const SizedBox(height: 4),
                      Text('₹$_todayEarningsInr',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: UptimeTheme.teal700)),
                      const Text('88% Instant IMPS Share', style: TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: UptimeTheme.gray200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ACCEPTANCE & RATING',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: UptimeTheme.gray500)),
                    const SizedBox(height: 4),
                    const Text('96.4%',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: UptimeTheme.dark)),
                    Text('★ ${profile.ratingAvg} (${profile.jobsCompleted} jobs)',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: UptimeTheme.amber700)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Incoming Emergency Dispatch Broadcasts (matching T09)
        const Text('INCOMING EMERGENCY BROADCASTS',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.7, color: UptimeTheme.gray500)),
        const SizedBox(height: 8),
        if (incomingJobs.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: UptimeTheme.gray200),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle_outline_rounded, color: UptimeTheme.teal600),
                SizedBox(width: 10),
                Expanded(child: Text('All broadcasts cleared. Listening for nearby breakdowns...')),
              ],
            ),
          )
        else
          ...incomingJobs.map((job) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: UptimeTheme.amber600, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: UptimeTheme.amber50, borderRadius: BorderRadius.circular(8)),
                          child: Text('URGENT • ${job.distanceKm} km away',
                              style: const TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w800, color: UptimeTheme.amber700)),
                        ),
                        Text('₹${job.payoutInr}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: UptimeTheme.teal700)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(job.asset, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                    Text('${job.plantName} • ${job.gateAddress}',
                        style: const TextStyle(fontSize: 12, color: UptimeTheme.gray500)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: UptimeTheme.gray50, borderRadius: BorderRadius.circular(10)),
                      child: Text('AI Brief: ${job.aiBrief}', style: const TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _declineJob(job),
                            child: const Text('Decline'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: fatigued ? null : () => _acceptJob(job, profile),
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text('Accept Dispatch'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )),
      ],
    );
  }

  // ── TAB 1: ACTIVE JOB EXECUTION, ARRIVAL OTP & 415V LOTO ─────────────────
  Widget _buildJobsTab() {
    final active = _activeJob;
    if (active == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No active job right now. Accept an incoming dispatch on the Duty tab.'),
        ),
      );
    }

    final allLotoDone = active.lotoIsolated && active.lotoTagged && active.lotoZeroEnergy;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: UptimeTheme.gray200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(active.id, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: UptimeTheme.gray500)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: UptimeTheme.teal50, borderRadius: BorderRadius.circular(8)),
                    child: Text(active.status,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(active.asset, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              Text('${active.plantName} • ${active.gateAddress}',
                  style: const TextStyle(fontSize: 12, color: UptimeTheme.gray500)),
              const SizedBox(height: 10),
              Text(active.aiBrief, style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 14),

              if (active.status == 'ACCEPTED') ...[
                TextField(
                  controller: _arrivalOtpCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: InputDecoration(
                    labelText: 'Customer Arrival OTP',
                    hintText: 'Ask plant owner for 6-digit gate code',
                    counterText: '',
                    errorText: _otpWorkError,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (_arrivalOtpCtrl.text.trim() != active.arrivalOtp) {
                        setState(() => _otpWorkError = 'Incorrect gate OTP. Confirm 6-digit code with Owner.');
                        return;
                      }
                      setState(() {
                        _otpWorkError = null;
                        active.status = 'IN_PROGRESS';
                        _arrivalOtpCtrl.clear();
                      });
                    },
                    icon: const Icon(Icons.verified_rounded, size: 18),
                    label: const Text('Verify Arrival OTP & Start Clock'),
                  ),
                ),
              ],

              if (active.status == 'IN_PROGRESS') ...[
                const Text('MANDATORY 415V LOTO SAFETY CHECKLIST',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UptimeTheme.amber700)),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: active.lotoIsolated,
                  title: const Text('Main 415V rotary isolator locked OFF', style: TextStyle(fontSize: 13)),
                  onChanged: (v) => setState(() => active.lotoIsolated = v ?? false),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: active.lotoTagged,
                  title: const Text('Personal danger tag attached to breaker', style: TextStyle(fontSize: 13)),
                  onChanged: (v) => setState(() => active.lotoTagged = v ?? false),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: active.lotoZeroEnergy,
                  title: const Text('0V verified across phases with Fluke multimeter', style: TextStyle(fontSize: 13)),
                  onChanged: (v) => setState(() => active.lotoZeroEnergy = v ?? false),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: allLotoDone ? () => _completeJob(active) : null,
                    icon: const Icon(Icons.lock_clock_rounded, size: 18),
                    label: Text('Complete & Release ₹${active.payoutInr} Escrow'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ── TAB 2: EARNINGS & INSTANT IMPS PAYOUT (T22-T23) ──────────────────────
  Widget _buildEarningsTab(TechnicianProfile profile) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [UptimeTheme.teal50, Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: UptimeTheme.teal600),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('WITHDRAWABLE ESCROW BALANCE',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
              const SizedBox(height: 6),
              Text('₹$_availableBalanceInr',
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: UptimeTheme.dark)),
              Text(
                profile.upiId.trim().isNotEmpty
                    ? 'Linked UPI: ${profile.upiId} • Zero IMPS Delay'
                    : 'Link a verified UPI ID in the KYC tab to enable instant IMPS payout',
                style: const TextStyle(fontSize: 12, color: UptimeTheme.gray500),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: (_availableBalanceInr <= 0 || profile.upiId.trim().isEmpty)
                      ? null
                      : () {
                          final amt = _availableBalanceInr;
                          setState(() {
                            _availableBalanceInr = 0;
                            _ledger.insert(0, {
                              'id': 'TX-${8950 + _ledger.length}',
                              'title': 'Instant IMPS Payout Request — ${profile.upiId}',
                              'amt': '-₹$amt',
                            });
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('₹$amt IMPS payout queued for ${profile.upiId} (preview settlement).'),
                              backgroundColor: UptimeTheme.teal600,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                  icon: const Icon(Icons.bolt_rounded, size: 18),
                  label: const Text('1-Tap Instant UPI Withdraw'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text('RECENT PAYOUT LEDGER',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.7, color: UptimeTheme.gray500)),
        const SizedBox(height: 8),
        ..._ledger.map((tx) {
          final isCredit = tx['amt']!.startsWith('+');
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isCredit ? UptimeTheme.teal50 : UptimeTheme.amber50,
                child: Icon(
                  isCredit ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                  color: isCredit ? UptimeTheme.teal600 : UptimeTheme.amber600,
                  size: 18,
                ),
              ),
              title: Text(tx['title']!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              subtitle: Text(tx['id']!, style: const TextStyle(fontSize: 11)),
              trailing: Text(
                tx['amt']!,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: isCredit ? UptimeTheme.teal700 : UptimeTheme.dark,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  // ── TAB 3: DPDP KYC & POLYGON NFT BADGES (T03, T25, T35-T37) ─────────────
  Widget _buildKycTab(TechnicianProfile profile) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: UptimeTheme.teal50,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: UptimeTheme.teal100),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.verified_user_rounded, color: UptimeTheme.teal600),
                  SizedBox(width: 8),
                  Text('DPDP Act 2023 Compliant e-KYC',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: UptimeTheme.teal900)),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Masked Aadhaar: XXXX-XXXX-${profile.aadhaarLast4 ?? '4829'} • 3D Selfie Liveness: ${_selfieLivenessVerified ? 'Passed' : 'Pending'} • ₹1 UPI Penny-Drop: ${_upiPennyDropVerified ? 'Verified' : 'Pending'}',
                style: const TextStyle(fontSize: 12, color: UptimeTheme.teal900),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: UptimeTheme.gray200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add Trade License / Certificate', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedTrade,
                decoration: const InputDecoration(labelText: 'Trade Category'),
                items: const [
                  DropdownMenuItem(value: 'HV_ELECTRICIAN', child: Text('HV Electrician (Regulated)')),
                  DropdownMenuItem(value: 'CNC_SPINDLE_TECH', child: Text('CNC & VMC Spindle Specialist')),
                  DropdownMenuItem(value: 'AUTO_EV_HV', child: Text('EV High-Voltage BMS (Regulated)')),
                ],
                onChanged: (v) => setState(() => _selectedTrade = v ?? 'HV_ELECTRICIAN'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _selectedTrack,
                decoration: const InputDecoration(labelText: 'Verification Track'),
                items: const [
                  DropdownMenuItem(value: 'LICENSED_TRACK_A', child: Text('Track A: Certified / Licensed')),
                  DropdownMenuItem(value: 'EXPERIENCED_USTAD', child: Text('Track B: Experienced Ustad (Non-Regulated)')),
                ],
                onChanged: (v) => setState(() => _selectedTrack = v ?? 'LICENSED_TRACK_A'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _docNumCtrl,
                decoration: const InputDecoration(
                  labelText: 'Masked Document / License ID',
                  hintText: 'e.g. XXXX-XXXX-4829 or CEA-2026-8841',
                ),
              ),
              if (_kycError != null) ...[
                const SizedBox(height: 8),
                Text(_kycError!, style: const TextStyle(color: UptimeTheme.danger, fontSize: 12, fontWeight: FontWeight.w700)),
              ],
              if (_kycSuccess != null) ...[
                const SizedBox(height: 8),
                Text(_kycSuccess!, style: const TextStyle(color: UptimeTheme.teal700, fontSize: 12, fontWeight: FontWeight.w700)),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(onPressed: _submitKyc, child: const Text('Submit for KYC Verification')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ..._docs.map((d) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.description_outlined, color: UptimeTheme.teal600),
                title: Text(d['type']!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                subtitle: Text(d['num']!, style: const TextStyle(fontSize: 12)),
                trailing: Text(d['status']!,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
              ),
            )),
      ],
    );
  }

  // ── TAB 4: SPECIALIST ACCOUNT & SIGN OUT (T34) ───────────────────────────
  Widget _buildAccountTab(TechnicianProfile profile, TechBaseZoneLocation baseZone) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: UptimeTheme.gray200),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: UptimeTheme.teal600,
                child: Text(
                  profile.fullName.trim().isNotEmpty ? profile.fullName.trim()[0].toUpperCase() : 'T',
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.fullName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                    Text('+91 ${profile.phone} • ${profile.industryType}',
                        style: const TextStyle(fontSize: 12, color: UptimeTheme.gray500)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: UptimeTheme.teal50, borderRadius: BorderRadius.circular(8)),
                      child: const Text('SESSION SAVED • AUTO SIGN-IN ENABLED',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dispatch Radar Radius: ${_serviceRadiusKm.round()} km',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                Slider(
                  value: _serviceRadiusKm,
                  min: 5,
                  max: 25,
                  divisions: 20,
                  activeColor: UptimeTheme.teal600,
                  onChanged: (v) => setState(() => _serviceRadiusKm = v),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.location_on_outlined, color: UptimeTheme.teal600),
                  title: const Text('Base Dispatch Zone', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: Text(baseZone.label, style: const TextStyle(fontSize: 12)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _openZonePicker,
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.cloud_done_outlined, color: UptimeTheme.teal600),
                  title: const Text('Live Backend Server', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: Text(AppConfig.apiUrl, style: const TextStyle(fontSize: 11)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: UptimeTheme.danger,
              side: const BorderSide(color: UptimeTheme.danger),
            ),
            onPressed: () async {
              await ref.read(technicianStateProvider.notifier).logout();
              if (!mounted) return;
              setState(() {
                _acceptedTerms = false;
                _otpSent = false;
                _isRegisterMode = false;
                _authError = null;
                _authInfo = null;
                _phoneCtrl.clear();
                _otpCtrl.clear();
                _regNameCtrl.clear();
                _tabIndex = 0;
              });
            },
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Sign Out'),
          ),
        ),
      ],
    );
  }
}

class _TradeSelectChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _TradeSelectChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? accent.withValues(alpha: 0.1) : UptimeTheme.gray50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? accent : UptimeTheme.gray200, width: selected ? 1.5 : 1),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: selected ? accent : UptimeTheme.gray500),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? accent : UptimeTheme.gray700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
