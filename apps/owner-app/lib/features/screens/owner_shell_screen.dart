import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import '../../core/network/dio_client.dart';
import '../../core/config/app_config.dart';
import '../../core/config/theme.dart';
import '../../core/services/owner_auth_service.dart';
import '../../core/services/owner_payment_service.dart';
import '../../core/utils/format_utils.dart';
import '../../shared/widgets/uptime_brand_logo.dart';
import '../data/atoz_catalog.dart';
import '../models/owner_models.dart';
import '../providers/owner_providers.dart';

class _SectorMeta {
  final String code;
  final String shortName;
  final String fullName;
  final String badge;
  final String heroTitle;
  final String heroSub;
  final String searchHint;
  final IconData icon;
  final Color accent;
  final Color softBg;
  final List<_CategoryTileData> categories;
  final String defaultAsset;
  final String defaultSymptom;

  const _SectorMeta({
    required this.code,
    required this.shortName,
    required this.fullName,
    required this.badge,
    required this.heroTitle,
    required this.heroSub,
    required this.searchHint,
    required this.icon,
    required this.accent,
    required this.softBg,
    required this.categories,
    required this.defaultAsset,
    required this.defaultSymptom,
  });
}

class _CategoryTileData {
  final String title;
  final String subtitle;
  final String techCount;
  final IconData icon;
  final Color accent;
  final Color bg;

  const _CategoryTileData({
    required this.title,
    required this.subtitle,
    required this.techCount,
    required this.icon,
    required this.accent,
    required this.bg,
  });
}

const Map<String, _SectorMeta> _kSectors = {
  'INDUSTRIAL': _SectorMeta(
    code: 'INDUSTRIAL',
    shortName: 'Industries',
    fullName: 'Industrial Machinery',
    badge: '1,151+ Heavy Machines',
    heroTitle: 'Factory Breakdown? Spindle or Boiler Down?',
    heroSub: 'Certified Fanuc, Siemens, IBR Boiler & PLC specialists at your plant in under 18 mins.',
    searchHint: "Search 'CNC Spindle', 'IBR Boiler', 'Hydraulic Press', 'ABB VFD'...",
    icon: Icons.precision_manufacturing_rounded,
    accent: UptimeTheme.industrial,
    softBg: UptimeTheme.industrialBg,
    defaultAsset: 'Siemens Sinumerik 828D CNC',
    defaultSymptom: 'F30002 DC Link Overvoltage alarm during spindle deceleration',
    categories: [
      _CategoryTileData(
        title: 'CNC & VMC Machines',
        subtitle: 'Fanuc • Siemens • Haas',
        techCount: '342 Techs',
        icon: Icons.settings_suggest_rounded,
        accent: Color(0xFF7C3AED),
        bg: Color(0xFFF5F3FF),
      ),
      _CategoryTileData(
        title: 'IBR Boilers & Burners',
        subtitle: 'Thermax • Steam • Valves',
        techCount: '189 Techs',
        icon: Icons.local_fire_department_rounded,
        accent: Color(0xFFD97706),
        bg: Color(0xFFFFFBEB),
      ),
      _CategoryTileData(
        title: 'Hydraulic & Pneumatics',
        subtitle: 'Rexroth • Cylinders • Seals',
        techCount: '276 Techs',
        icon: Icons.compress_rounded,
        accent: Color(0xFF0284C7),
        bg: Color(0xFFF0F9FF),
      ),
      _CategoryTileData(
        title: '3-Phase Motors & VFDs',
        subtitle: 'ABB • Rewinding • Bearings',
        techCount: '412 Techs',
        icon: Icons.bolt_rounded,
        accent: Color(0xFF0D9488),
        bg: Color(0xFFF0FDFA),
      ),
    ],
  ),
  'AUTOMOBILE': _SectorMeta(
    code: 'AUTOMOBILE',
    shortName: 'Automobile',
    fullName: 'Automobile & EV Fleet',
    badge: '24/7 Roadside & EV SOS',
    heroTitle: 'Stranded on Highway or Vehicle Breakdown?',
    heroSub: '60-Second SOS Live Auction, OBD-II Scanner, EV High-Voltage Rescue & Battery Jump.',
    searchHint: "Search 'Battery Jumpstart', 'EV Charging', 'Flat Tyre', 'Clutch'...",
    icon: Icons.directions_car_filled_rounded,
    accent: UptimeTheme.automobile,
    softBg: UptimeTheme.automobileBg,
    defaultAsset: 'Tata Nexon EV Empowered+ LR',
    defaultSymptom: 'HV System Critical Alert & 12V auxiliary voltage drop on highway',
    categories: [
      _CategoryTileData(
        title: 'Roadside Battery Jump',
        subtitle: '15-min SOS • Exide / Amaron',
        techCount: '520 Techs',
        icon: Icons.battery_charging_full_rounded,
        accent: Color(0xFFE11D48),
        bg: Color(0xFFFFF1F2),
      ),
      _CategoryTileData(
        title: 'EV Battery & Motor BMS',
        subtitle: 'Tata • Ola • Ather • MG',
        techCount: '164 Techs',
        icon: Icons.ev_station_rounded,
        accent: Color(0xFF0D9488),
        bg: Color(0xFFF0FDFA),
      ),
      _CategoryTileData(
        title: 'Engine & Transmission',
        subtitle: 'OBD-II • Diesel & Petrol',
        techCount: '390 Techs',
        icon: Icons.car_repair_rounded,
        accent: Color(0xFF0284C7),
        bg: Color(0xFFF0F9FF),
      ),
      _CategoryTileData(
        title: 'Heavy Trucks & Fleet',
        subtitle: 'BS6 • Air Brakes • Injectors',
        techCount: '215 Techs',
        icon: Icons.local_shipping_rounded,
        accent: Color(0xFFD97706),
        bg: Color(0xFFFFFBEB),
      ),
    ],
  ),
  'ELECTRONICS': _SectorMeta(
    code: 'ELECTRONICS',
    shortName: 'Electronics',
    fullName: 'Electronics & HVAC',
    badge: 'Home & Office Appliances',
    heroTitle: 'Inverter AC Not Cooling or Board Fault?',
    heroSub: 'Doorstep chip-level repair with Privacy Data Lock & transparent 90-day spare warranty.',
    searchHint: "Search 'Inverter AC Gas', 'Fridge PCB', 'Laptop Board', 'UPS'...",
    icon: Icons.memory_rounded,
    accent: UptimeTheme.electronics,
    softBg: UptimeTheme.electronicsBg,
    defaultAsset: 'Daikin 1.8T VRV Smart Inverter AC',
    defaultSymptom: 'Error Code U4 / L5 outdoor inverter IPM communication fault',
    categories: [
      _CategoryTileData(
        title: 'Inverter AC & HVAC',
        subtitle: 'Daikin • LG • R32 Gas Refill',
        techCount: '610 Techs',
        icon: Icons.ac_unit_rounded,
        accent: Color(0xFF0891B2),
        bg: Color(0xFFECFEFF),
      ),
      _CategoryTileData(
        title: 'Commercial Cooling',
        subtitle: 'Deep Freezers • Compressors',
        techCount: '298 Techs',
        icon: Icons.kitchen_rounded,
        accent: Color(0xFF0284C7),
        bg: Color(0xFFF0F9FF),
      ),
      _CategoryTileData(
        title: 'Laptops, Servers & UPS',
        subtitle: 'Motherboard • Data Lock',
        techCount: '430 Techs',
        icon: Icons.laptop_mac_rounded,
        accent: Color(0xFF4F46E5),
        bg: Color(0xFFEEF2FF),
      ),
      _CategoryTileData(
        title: 'Solar Inverters & RO',
        subtitle: 'Hybrid Inverters • Membranes',
        techCount: '185 Techs',
        icon: Icons.solar_power_rounded,
        accent: Color(0xFFD97706),
        bg: Color(0xFFFFFBEB),
      ),
    ],
  ),
};

class OwnerRootScreen extends ConsumerStatefulWidget {
  const OwnerRootScreen({super.key});

  @override
  ConsumerState<OwnerRootScreen> createState() => _OwnerRootScreenState();
}

class _OwnerRootScreenState extends ConsumerState<OwnerRootScreen> {
  int _tabIndex = 0;
  final _searchCtrl = TextEditingController();
  final _assetCtrl = TextEditingController(text: 'Siemens Sinumerik 828D CNC');
  final _symptomCtrl = TextEditingController(
    text: 'F30002 DC Link Overvoltage alarm during spindle deceleration',
  );
  String _urgency = 'HIGH';
  bool _triageRan = false;
  bool _triageBusy = false;
  String? _attachedImageNote;
  String? _attachedVoiceNote;
  String? _attachedVideoNote;
  final List<Map<String, dynamic>> _attachedMedia = [];
  bool _paymentBusy = false;
  String _searchQuery = '';
  String _aiCause = 'Braking resistor open-circuit or DC bus capacitor drift';
  String _aiCostBand = '₹850 – ₹1,650';
  int _aiCostMin = 850;
  int _aiCostMax = 1650;
  int? _negotiatedPriceInr;
  String _aiSafety = 'Mandatory 415V Lockout-Tagout (LOTO) required before opening drive cabinet.';
  List<String> _aiSolutions = const [];
  List<Map<String, dynamic>> _aiMatchedTechs = const [];
  final ImagePicker _imagePicker = ImagePicker();
  Timer? _trackingPollTimer;

  static const _facilities = [
    SelectedLocation(
      label: 'Peenya Factory Unit #4',
      addressLine: 'Plot 42-B, Peenya Industrial Area Stage IV, Bengaluru 560058',
      areaCluster: 'Peenya Industrial Cluster',
      etaBadge: '12 mins SLA',
    ),
    SelectedLocation(
      label: 'Whitefield EV Logistics Hub',
      addressLine: 'EPIP Zone Phase 2, Whitefield, Bengaluru 560066',
      areaCluster: 'Whitefield Corridor',
      etaBadge: '14 mins SLA',
    ),
    SelectedLocation(
      label: 'Bommasandra Precision Plant',
      addressLine: 'Jigani Link Road, Bommasandra, Bengaluru 560099',
      areaCluster: 'Bommasandra Hub',
      etaBadge: '15 mins SLA',
    ),
    SelectedLocation(
      label: 'Indiranagar 100ft Rd Office',
      addressLine: 'Level 3, Tech Park Towers, Indiranagar, Bengaluru 560038',
      areaCluster: 'Central Bengaluru',
      etaBadge: '10 mins SLA',
    ),
  ];

  static const _languages = [
    'EN • English',
  ];

  @override
  void dispose() {
    _trackingPollTimer?.cancel();
    _searchCtrl.dispose();
    _assetCtrl.dispose();
    _symptomCtrl.dispose();
    super.dispose();
  }

  _SectorMeta _metaFor(String industry) {
    final key = industry.toUpperCase() == 'AUTOMOTIVE' ? 'AUTOMOBILE' : industry.toUpperCase();
    return _kSectors[key] ?? _kSectors['INDUSTRIAL']!;
  }

  void _selectSector(String sectorCode) {
    final meta = _metaFor(sectorCode);
    ref.read(selectedIndustryProvider.notifier).select(meta.code);
    setState(() {
      _assetCtrl.text = meta.defaultAsset;
      _symptomCtrl.text = meta.defaultSymptom;
      _triageRan = false;
    });
  }

  /// Core Guest-First Gate (matching design-system/index.html):
  /// - If already signed in -> runs [onAuthorized] immediately!
  /// - If guest -> slides up Service Auth Sheet with real Render OTP verification.
  ///   Once verified, persists session permanently and immediately executes [onAuthorized].
  Future<void> _requireAuthForService({
    required String actionLabel,
    required VoidCallback onAuthorized,
    bool startInRegister = false,
  }) async {
    final currentUser = ref.read(ownerAuthProvider).valueOrNull;
    if (currentUser != null) {
      onAuthorized();
      return;
    }

    final signedInUser = await showModalBottomSheet<OwnerUser>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _OwnerServiceAuthSheet(
        actionLabel: actionLabel,
        initialSector: ref.read(selectedIndustryProvider),
        startInRegister: startInRegister,
      ),
    );

    if (signedInUser != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome, ${signedInUser.fullName}! Session saved.'),
          backgroundColor: UptimeTheme.teal600,
          behavior: SnackBarBehavior.floating,
        ),
      );
      onAuthorized();
    }
  }

  Future<void> _promptMediaNote({
    required String title,
    required String hint,
    required String initial,
    required void Function(String value) onSaved,
  }) async {
    final ctrl = TextEditingController(text: initial);
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        content: TextField(
          controller: ctrl,
          maxLines: 2,
          decoration: InputDecoration(
            hintText: hint,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != null && mounted) {
      onSaved(saved);
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await _imagePicker.pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
      if (picked == null) return;
      final bytes = await File(picked.path).readAsBytes();
      if (bytes.length > 8 * 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Photo exceeds 8 MB limit.')),
          );
        }
        return;
      }
      final mime = picked.name.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg';
      setState(() {
        _attachedImageNote = picked.name;
        _attachedMedia.removeWhere((m) => m['kind'] == 'PHOTO');
        _attachedMedia.add({
          'kind': 'PHOTO',
          'fileName': picked.name,
          'mimeType': mime,
          'dataBase64': base64Encode(bytes),
        });
      });
    } catch (_) {}
  }

  Future<void> _pickVoiceAudio() async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.audio, withData: true);
      if (result == null || result.files.isEmpty) return;
      final f = result.files.first;
      final bytes = f.bytes ?? (f.path != null ? await File(f.path!).readAsBytes() : null);
      if (bytes == null || bytes.length > 8 * 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Audio file missing or exceeds 8 MB limit.')),
          );
        }
        return;
      }
      final ext = (f.extension ?? 'mp3').toLowerCase();
      final mime = ext == 'wav' ? 'audio/wav' : ext == 'm4a' ? 'audio/mp4' : 'audio/mpeg';
      setState(() {
        _attachedVoiceNote = f.name;
        _attachedMedia.removeWhere((m) => m['kind'] == 'VOICE');
        _attachedMedia.add({
          'kind': 'VOICE',
          'fileName': f.name,
          'mimeType': mime,
          'dataBase64': base64Encode(bytes),
        });
      });
    } catch (_) {}
  }

  Future<void> _pickVideo() async {
    try {
      final picked = await _imagePicker.pickVideo(source: ImageSource.gallery, maxDuration: const Duration(seconds: 30));
      if (picked == null) return;
      final bytes = await File(picked.path).readAsBytes();
      if (bytes.length > 15 * 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Video exceeds 15 MB limit.')),
          );
        }
        return;
      }
      setState(() {
        _attachedVideoNote = picked.name;
        _attachedMedia.removeWhere((m) => m['kind'] == 'VIDEO');
        _attachedMedia.add({
          'kind': 'VIDEO',
          'fileName': picked.name,
          'mimeType': 'video/mp4',
          'dataBase64': base64Encode(bytes),
        });
      });
    } catch (_) {}
  }

  Future<void> _runAiTriage(String sectorCode) async {
    final asset = _assetCtrl.text.trim();
    final symptom = _symptomCtrl.text.trim();
    final attachments = <String>[
      if (_attachedImageNote != null && _attachedImageNote!.isNotEmpty) 'Image: $_attachedImageNote',
      if (_attachedVoiceNote != null && _attachedVoiceNote!.isNotEmpty) 'Voice: $_attachedVoiceNote',
      if (_attachedVideoNote != null && _attachedVideoNote!.isNotEmpty) 'Video: $_attachedVideoNote',
    ];
    final combinedPrompt = [
      if (asset.isNotEmpty) 'Equipment: $asset',
      if (symptom.isNotEmpty) 'Symptom: $symptom',
      if (attachments.isNotEmpty) 'Attachments: ${attachments.join(' | ')}',
    ].join('. ');

    setState(() {
      _triageBusy = true;
      _negotiatedPriceInr = null;
    });

    final dio = ref.read(dioClientProvider);
    final backendIndustry = sectorCode == 'AUTOMOBILE' ? 'AUTOMOTIVE' : sectorCode;

    try {
      final res = await dio.post(
        '/ai/diagnose',
        data: {
          'industry': backendIndustry,
          'description': combinedPrompt.isNotEmpty ? combinedPrompt : 'General equipment breakdown',
          if (_attachedMedia.isNotEmpty) 'attachments': _attachedMedia,
        },
      );
      final body = res.data;
      if (body is Map<String, dynamic> && body['success'] == true && body['data'] is Map<String, dynamic>) {
        final d = body['data'] as Map<String, dynamic>;
        final cause = d['predictedCause']?.toString() ?? '';
        final minCost = (d['estimatedCostMin'] as num?)?.toInt() ?? 850;
        final maxCost = (d['estimatedCostMax'] as num?)?.toInt() ?? 2500;
        final warnings = (d['safetyWarnings'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [];
        final solutions = (d['recommendedSolutions'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [];
        List<Map<String, dynamic>> previewTechs = const [];
        try {
          final matchRes = await dio.post('/matching/preview', data: {
            'industry': backendIndustry,
            'problemCategory': d['faultCategory']?.toString(),
            'urgency': d['severity']?.toString() ?? _urgency,
            'estimatedCostMax': maxCost,
          });
          final mb = matchRes.data;
          if (mb is Map<String, dynamic> && mb['success'] == true && mb['data'] is List) {
            previewTechs = (mb['data'] as List).whereType<Map<String, dynamic>>().take(3).toList();
          }
        } catch (_) {}

        if (mounted && cause.isNotEmpty) {
          setState(() {
            _triageRan = true;
            _triageBusy = false;
            _aiCause = cause;
            _aiCostMin = minCost;
            _aiCostMax = maxCost > 0 ? maxCost : 2500;
            _aiCostBand = '₹$_aiCostMin – ₹$_aiCostMax';
            _aiSolutions = solutions.isNotEmpty
                ? solutions
                : _fallbackSolutionsFor(sectorCode);
            _aiSafety = warnings.isNotEmpty
                ? warnings.first
                : 'Follow standard LOTO / PPE isolation before inspecting live equipment.';
            _aiMatchedTechs = previewTechs;
          });
          return;
        }
      }
    } catch (_) {
      // Fall back to deterministic contextual analysis when offline or waking up
    }

    if (!mounted) return;
    final query = '$asset $symptom'.toLowerCase();
    setState(() {
      _triageRan = true;
      _triageBusy = false;
      _aiSolutions = _fallbackSolutionsFor(sectorCode);
      _aiMatchedTechs = const [];
      if (query.contains('boiler') || query.contains('steam') || query.contains('pressure vessel')) {
        _aiCause = 'AI Preview (${asset.isNotEmpty ? asset : 'Industrial Boiler'}): Safety valve pressure drift, feedwater scale buildup, or burner flame-sensor fault';
        _aiCostMin = 1450;
        _aiCostMax = 4200;
        _aiCostBand = '₹1,450 – ₹4,200';
        _aiSafety = 'MANDATORY IBR SAFETY: Depressurize steam drum to 0 bar and assign an IBR Class-I certified engineer only.';
      } else if (query.contains('ev') || query.contains('bms') || query.contains('hybrid') || sectorCode == 'AUTOMOBILE') {
        _aiCause = asset.isNotEmpty
            ? 'AI Preview ($asset): ${symptom.isNotEmpty ? symptom : 'EV BMS contactor isolation fault or 12V auxiliary battery sag'}'
            : 'AI Preview: EV BMS contactor isolation fault or 12V auxiliary AGM battery sag';
        _aiCostMin = 850;
        _aiCostMax = 2400;
        _aiCostBand = '₹850 – ₹2,400';
        _aiSafety = 'Engage HV service disconnect and wear Class 0 insulated gloves before probing.';
      } else if (query.contains('ac') || query.contains('fridge') || query.contains('washing') || query.contains('laptop') || sectorCode == 'ELECTRONICS') {
        _aiCause = asset.isNotEmpty
            ? 'AI Preview ($asset): ${symptom.isNotEmpty ? symptom : 'Inverter IPM communication drop (Error U4/L5) or aged DC filter cap'}'
            : 'AI Preview: Outdoor inverter IPM communication drop (Error U4/L5) or aged DC filter cap';
        _aiCostMin = 650;
        _aiCostMax = 1950;
        _aiCostBand = '₹650 – ₹1,950';
        _aiSafety = 'Isolate main 230V MCB and discharge DC link capacitors before touching PCB.';
      } else {
        _aiCause = asset.isNotEmpty
            ? 'AI Preview ($asset): ${symptom.isNotEmpty ? symptom : 'Spindle angular bearing harmonic drift (+4.2 dB) & contactor coil wear'}'
            : 'AI Preview: Spindle angular bearing harmonic drift (+4.2 dB) & M65 contactor coil wear';
        _aiCostMin = 850;
        _aiCostMax = 1650;
        _aiCostBand = '₹850 – ₹1,650';
        _aiSafety = 'Mandatory 415V Lockout-Tagout (LOTO) required before opening drive cabinet.';
      }
    });
  }

  List<String> _fallbackSolutionsFor(String sectorCode) {
    if (sectorCode == 'AUTOMOBILE') {
      return const [
        'Park safely and isolate ignition/12V terminal before probing sensors.',
        'Scan OBD-II / ECU fault codes and inspect DEF/fuel harness connectors.',
        'Dispatch a certified L2/L3 mobile mechanic for calibrated part replacement.',
      ];
    }
    if (sectorCode == 'ELECTRONICS') {
      return const [
        'Transfer critical load to Maintenance Bypass before isolating UPS batteries.',
        'Inspect DC link capacitors for swelling and check cooling fan airflow.',
        'Schedule a certified power electronics engineer for ESR/board-level repair.',
      ];
    }
    return const [
      'Isolate 415V main breaker (LOTO) and verify 0V with a CAT IV multimeter.',
      'Check spindle bearing play, drive belt tension, and thermal trip flags.',
      'Assign a verified L3 industrial specialist for calibrated repair & run test.',
    ];
  }

  Future<void> _openNegotiationSheet(String sectorCode) async {
    final quoteCtrl = TextEditingController(text: _aiCostMax.toString());
    final offerCtrl = TextEditingController(text: ((_aiCostMin + _aiCostMax) ~/ 2).toString());
    String mediatorMsg = 'Enter the technician quote and your target offer to let Gemini AI mediate a fair midpoint.';
    int? mediatedVal;
    int? savingsVal;
    bool busy = false;
    int round = 1;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('AI-Mediated Price Negotiation', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('Fair market benchmark: $_aiCostBand', style: const TextStyle(fontSize: 12, color: UptimeTheme.gray700)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: quoteCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Tech Quote (₹)', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: offerCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Your Offer (₹)', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: UptimeTheme.teal50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: UptimeTheme.teal100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(mediatorMsg, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    if (mediatedVal != null) ...[
                      const SizedBox(height: 6),
                      Text('AI Mediated Price: ₹$mediatedVal (Savings: ₹${savingsVal ?? 0})',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: busy
                          ? null
                          : () async {
                              final q = double.tryParse(quoteCtrl.text.trim()) ?? _aiCostMax.toDouble();
                              final o = double.tryParse(offerCtrl.text.trim()) ?? ((_aiCostMin + _aiCostMax) / 2.0);
                              setModalState(() => busy = true);
                              try {
                                final dio = ref.read(dioClientProvider);
                                final res = await dio.post('/ai/negotiate', data: {
                                  'quotedPrice': q,
                                  'ownerOffer': o,
                                  'estimatedCostMin': _aiCostMin,
                                  'estimatedCostMax': _aiCostMax,
                                  'faultCategory': _aiCause,
                                  'city': 'Bengaluru',
                                  'round': round,
                                });
                                final d = res.data['data'] as Map<String, dynamic>;
                                setModalState(() {
                                  busy = false;
                                  round++;
                                  mediatedVal = (d['mediatedPrice'] as num?)?.round() ??
                                      (d['recommendedCounterOffer'] as num?)?.round() ??
                                      ((q + o) / 2).round();
                                  savingsVal = (d['ownerSavings'] as num?)?.round() ?? (q - mediatedVal!).round();
                                  mediatorMsg = d['mediatorMessage']?.toString() ?? 'Balanced counter-offer ready.';
                                  offerCtrl.text = mediatedVal.toString();
                                });
                              } catch (_) {
                                final med = (((q * 0.45) + (o * 0.35) + (((_aiCostMin + _aiCostMax) / 2.0) * 0.20)))
                                    .round()
                                    .clamp(_aiCostMin, q.round());
                                setModalState(() {
                                  busy = false;
                                  round++;
                                  mediatedVal = med;
                                  savingsVal = (q.round() - med).clamp(0, 999999);
                                  mediatorMsg =
                                      'Neutral AI Mediator suggests ₹$med (fair band $_aiCostBand), saving ₹$savingsVal while protecting technician margin.';
                                  offerCtrl.text = med.toString();
                                });
                              }
                            },
                      child: Text(busy ? 'Mediating...' : 'Ask AI Mediator'),
                    ),
                  ),
                  if (mediatedVal != null) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() => _negotiatedPriceInr = mediatedVal);
                          Navigator.of(ctx).pop();
                        },
                        child: Text('Lock ₹$mediatedVal'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _bookTechnician(TechnicianCandidate tech, String sectorCode, {String path = 'PATH_C_DIRECT_TECH'}) async {
    await _requireAuthForService(
      actionLabel: 'Book ${tech.fullName} (${FormatUtils.formatInr(tech.estimatedQuoteInr)})',
      onAuthorized: () async {
        final assetName = _assetCtrl.text.trim().isNotEmpty ? _assetCtrl.text.trim() : _metaFor(sectorCode).defaultAsset;
        final symptomNote = _symptomCtrl.text.trim();
        final jobTitle = symptomNote.isNotEmpty ? '$assetName — $symptomNote' : '$assetName — Field Repair';
        final job = await ref.read(ownerJobsProvider.notifier).createJobWithPath(
              title: jobTitle,
              industry: sectorCode,
              urgency: _urgency,
              resolutionPath: path,
              technician: tech,
              videoConsultCredited: path == 'ESCALATED_FROM_VIDEO',
              negotiatedQuoteInr: _negotiatedPriceInr?.toDouble(),
            );
        if (!mounted) return;
        setState(() => _tabIndex = 1);
        _showLiveTrackingSheet(job);
      },
    );
  }

  void _showLiveTrackingSheet(OwnerJob job) {
    String liveStatus = job.status;
    double liveLat = 12.9716;
    double liveLng = 77.5946;
    int liveEta = job.etaMinutes;
    _trackingPollTimer?.cancel();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          _trackingPollTimer ??= Timer.periodic(const Duration(seconds: 4), (_) async {
            if (!ctx.mounted) {
              _trackingPollTimer?.cancel();
              return;
            }
            try {
              final dio = ref.read(dioClientProvider);
              final trkRes = await dio.get('/tracking/${job.id}');
              final trk = trkRes.data?['data'];
              if (trk is Map<String, dynamic> && ctx.mounted) {
                setModalState(() {
                  liveLat = (trk['lat'] as num?)?.toDouble() ?? liveLat;
                  liveLng = (trk['lng'] as num?)?.toDouble() ?? liveLng;
                  liveEta = (trk['etaMinutes'] as num?)?.toInt() ?? liveEta;
                });
              }
              final jobRes = await dio.get('/jobs/${job.id}');
              final jb = jobRes.data?['data'];
              if (jb is Map<String, dynamic> && ctx.mounted) {
                setModalState(() {
                  liveStatus = jb['status']?.toString() ?? liveStatus;
                });
              }
            } catch (_) {}
          });

          return Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Live Dispatch • ${job.jobNumber}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: UptimeTheme.teal50, borderRadius: BorderRadius.circular(20)),
                      child: Text(liveStatus, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 190,
                    width: double.infinity,
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: LatLng(liveLat, liveLng),
                        initialZoom: 14.0,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.uptime.uptime_owner_app',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(liveLat, liveLng),
                              width: 40,
                              height: 40,
                              child: const Icon(Icons.engineering_rounded, color: UptimeTheme.teal600, size: 34),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: UptimeTheme.dark,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.radar_rounded, color: UptimeTheme.teal500, size: 18),
                          SizedBox(width: 8),
                          Text('LIVE GPS & 500M GEOFENCE RADAR', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Technician: ${job.technicianName} (${job.technicianRating}★)', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('ETA: ~$liveEta mins • GPS: ${liveLat.toStringAsFixed(4)}, ${liveLng.toStringAsFixed(4)}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(10)),
                        child: Text('Arrival Gate OTP: ${job.arrivalOtp}',
                            style: const TextStyle(color: UptimeTheme.amber100, fontSize: 13, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          _showVideoConsultRoom(job.industry, jobId: job.id);
                        },
                        icon: const Icon(Icons.videocam_rounded, size: 18),
                        label: const Text('Video Call'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.check_circle_outline, size: 18),
                        label: const Text('Track in Bookings'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    ).whenComplete(() {
      _trackingPollTimer?.cancel();
      _trackingPollTimer = null;
    });
  }

  Future<void> _showVideoConsultRoom(String sectorCode, {int? jobId}) async {
    String channelInfo = 'Connecting Agora RTC...';
    try {
      final dio = ref.read(dioClientProvider);
      final res = await dio.post('/calls/${jobId ?? 1}/token', data: {'callType': 'VIDEO'});
      final d = res.data?['data'];
      if (d is Map<String, dynamic>) {
        channelInfo = 'Channel: ${d['channelName'] ?? 'uptime-live'} • Token Ready';
      }
    } catch (_) {
      channelInfo = 'Agora RTC Channel Ready (Demo Mode)';
    }
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.videocam_rounded, color: UptimeTheme.teal600),
            const SizedBox(width: 8),
            Expanded(child: Text('Live HD Video (${_metaFor(sectorCode).shortName})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(color: UptimeTheme.dark, borderRadius: BorderRadius.circular(14)),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_pin_rounded, color: UptimeTheme.teal500, size: 46),
                    const SizedBox(height: 8),
                    const Text('Connected to L3 Senior Engineer', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(channelInfo, style: const TextStyle(color: Colors.white60, fontSize: 11)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              '₹199 fee is 100% credited if you escalate to an on-site visit.',
              style: TextStyle(fontSize: 11, color: UptimeTheme.gray700),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('End Call')),
        ],
      ),
    );
  }

  Future<void> _executeRazorpayPayment({
    required double amountInr,
    required String description,
    required String purpose,
    int? jobId,
    required void Function(VerifiedPaymentResult result) onVerified,
  }) async {
    final user = ref.read(ownerAuthProvider).valueOrNull;
    if (user == null || _paymentBusy) return;

    setState(() => _paymentBusy = true);
    try {
      final result = await ref.read(ownerPaymentServiceProvider).payWithRazorpay(
            amountInr: amountInr,
            description: description,
            purpose: purpose,
            user: user,
            jobId: jobId,
          );
      if (!mounted) return;
      onVerified(result);
    } on PaymentFlowException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment not completed: ${e.message}'),
          backgroundColor: UptimeTheme.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Razorpay checkout failed. Please try again.'),
          backgroundColor: UptimeTheme.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _paymentBusy = false);
    }
  }

  Future<void> _startVideoConsult(String sectorCode) async {
    await _requireAuthForService(
      actionLabel: 'Start ₹199 Live HD Video Consultation',
      onAuthorized: () {
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.videocam_rounded, color: UptimeTheme.teal600),
                SizedBox(width: 10),
                Expanded(child: Text('Agora HD Video Consult', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Connecting you to a certified ${_metaFor(sectorCode).shortName} Level-3 Engineer with live AR pointer.',
                  style: const TextStyle(fontSize: 13, color: UptimeTheme.gray700),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: UptimeTheme.teal50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: UptimeTheme.teal100),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.verified_rounded, color: UptimeTheme.teal600, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '₹199 Razorpay Escrow fee is 100% credited if an on-site visit is required.',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: UptimeTheme.teal900),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _executeRazorpayPayment(
                    amountInr: 199,
                    description: 'UPTIME HD Video Consult (${_metaFor(sectorCode).shortName})',
                    purpose: 'VIDEO_CONSULT',
                    onVerified: (result) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('₹199 verified (${result.paymentId}) • Engineer joining video room!'),
                          backgroundColor: UptimeTheme.teal600,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  );
                },
                child: const Text('Pay ₹199 via Razorpay'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _triggerHighwaySos() async {
    await _requireAuthForService(
      actionLabel: 'Broadcast 60-Second Highway SOS Auction',
      onAuthorized: () {
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.sos_rounded, color: UptimeTheme.automobile),
                SizedBox(width: 10),
                Expanded(child: Text('60s Highway SOS Live', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
              ],
            ),
            content: const Text(
              'Broadcasting your GPS pin to 14 verified EV & Roadside rescue vans within 8 km. Average arrival: 14 minutes.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: UptimeTheme.automobile),
                onPressed: () {
                  Navigator.pop(ctx);
                  setState(() => _tabIndex = 1);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('SOS Broadcast Active! Arun Prakash (9 min ETA) accepted.'),
                      backgroundColor: UptimeTheme.automobile,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: const Text('Confirm SOS'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openLocationPicker() {
    final current = ref.read(selectedLocationProvider);
    final customCtrl = TextEditingController(text: current.addressLine);
    bool fetchingGps = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(color: UptimeTheme.gray300, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Service Location', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const Text('Use live GPS or type your plant, yard, or home address.',
                      style: TextStyle(fontSize: 12, color: UptimeTheme.gray500)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: fetchingGps
                          ? null
                          : () async {
                              setSheetState(() => fetchingGps = true);
                              try {
                                const channel = MethodChannel('uptime/device');
                                final coords = await channel.invokeMapMethod<String, dynamic>('getLiveLocation');
                                if (coords != null && coords['lat'] != null && coords['lng'] != null) {
                                  final lat = (coords['lat'] as num).toStringAsFixed(4);
                                  final lng = (coords['lng'] as num).toStringAsFixed(4);
                                  ref.read(selectedLocationProvider.notifier).selectLocation(
                                        SelectedLocation(
                                          label: 'Live GPS ($lat, $lng)',
                                          addressLine: 'GPS Pin: $lat, $lng',
                                          areaCluster: 'Live GPS Location',
                                          etaBadge: '15 mins SLA',
                                        ),
                                      );
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  return;
                                }
                              } catch (_) {
                                // Fallback to manual entry if GPS unavailable
                              } finally {
                                if (ctx.mounted) setSheetState(() => fetchingGps = false);
                              }
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Enable GPS permission or type your address below.'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                      icon: fetchingGps
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.my_location_rounded, size: 18),
                      label: Text(fetchingGps ? 'Detecting GPS...' : 'Use Live GPS Location'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: customCtrl,
                          decoration: const InputDecoration(
                            isDense: true,
                            labelText: 'Type Address / Area / City',
                            hintText: 'e.g. Plot 14, Bommasandra, Bengaluru',
                            prefixIcon: Icon(Icons.edit_location_alt_outlined, size: 18),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          final typed = customCtrl.text.trim();
                          if (typed.isEmpty) return;
                          final shortLabel = typed.split(',').first.trim();
                          ref.read(selectedLocationProvider.notifier).selectLocation(
                                SelectedLocation(
                                  label: shortLabel.isNotEmpty ? shortLabel : 'Custom Location',
                                  addressLine: typed,
                                  areaCluster: shortLabel,
                                  etaBadge: '15 mins SLA',
                                ),
                              );
                          Navigator.pop(ctx);
                        },
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text('SAVED CLUSTERS',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: UptimeTheme.gray500)),
                  const SizedBox(height: 8),
                  ..._facilities.map((loc) {
                    final active = loc.label == current.label;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          ref.read(selectedLocationProvider.notifier).selectLocation(loc);
                          Navigator.pop(ctx);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: active ? UptimeTheme.teal50 : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: active ? UptimeTheme.teal600 : UptimeTheme.gray200,
                              width: active ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                active ? Icons.location_on_rounded : Icons.location_on_outlined,
                                color: active ? UptimeTheme.teal600 : UptimeTheme.gray500,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(loc.label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                    const SizedBox(height: 2),
                                    Text(loc.addressLine, style: const TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: UptimeTheme.teal100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(loc.etaBadge,
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: UptimeTheme.teal900)),
                              ),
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
        },
      ),
    );
  }

  void _cycleLanguage() {
    ref.read(selectedLanguageProvider.notifier).select('EN • English');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Language is standardized to English'),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openAddAssetDialog() {
    _requireAuthForService(
      actionLabel: 'Register Machine, Vehicle, or Appliance Digital Twin',
      onAuthorized: () {
        final nameCtrl = TextEditingController();
        final modelCtrl = TextEditingController();
        String sector = ref.read(selectedIndustryProvider);
        showDialog<void>(
          context: context,
          builder: (ctx) => StatefulBuilder(
            builder: (ctx, setLocal) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Register New Asset', style: TextStyle(fontWeight: FontWeight.w800)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: sector,
                    decoration: const InputDecoration(labelText: 'Sector'),
                    items: const [
                      DropdownMenuItem(value: 'INDUSTRIAL', child: Text('Industrial Machinery')),
                      DropdownMenuItem(value: 'AUTOMOBILE', child: Text('Automobile & EV Fleet')),
                      DropdownMenuItem(value: 'ELECTRONICS', child: Text('Electronics & HVAC')),
                    ],
                    onChanged: (v) => setLocal(() => sector = v ?? 'INDUSTRIAL'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Asset Name', hintText: 'e.g. Haas VF-2 CNC Mill'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: modelCtrl,
                    decoration: const InputDecoration(labelText: 'Model / Serial Number', hintText: 'e.g. SN-2026-4410'),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty) return;
                    ref.read(ownerAssetsProvider.notifier).addAsset(
                          name: nameCtrl.text.trim(),
                          category: sector,
                          modelNumber: modelCtrl.text.trim().isEmpty ? 'UPT-REG-2026' : modelCtrl.text.trim(),
                        );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Save Asset'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authAsync = ref.watch(ownerAuthProvider);
    final user = authAsync.valueOrNull;
    final location = ref.watch(selectedLocationProvider);
    final sectorCode = ref.watch(selectedIndustryProvider);
    final meta = _metaFor(sectorCode);
    final lang = ref.watch(selectedLanguageProvider);
    final cart = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 66,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: UptimeTheme.gray200),
        ),
        titleSpacing: 14,
        title: InkWell(
          onTap: _openLocationPicker,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: UptimeTheme.teal50,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: UptimeTheme.teal100),
                  ),
                  child: const Icon(Icons.location_on_rounded, color: UptimeTheme.teal600, size: 20),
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
                              location.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: UptimeTheme.dark,
                              ),
                            ),
                          ),
                          const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: UptimeTheme.teal600),
                        ],
                      ),
                      Text(
                        '${location.areaCluster} • ${location.etaBadge}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: UptimeTheme.gray500, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          InkWell(
            onTap: _cycleLanguage,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: UptimeTheme.gray100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: UptimeTheme.gray200),
              ),
              child: Text(
                lang.split(' ').first,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UptimeTheme.gray700),
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (user == null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: UptimeTheme.teal600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: const Size(64, 36),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => _requireAuthForService(
                  actionLabel: 'Sign in to manage bookings, escrow & assets',
                  onAuthorized: () {},
                ),
                child: const Text('Sign In', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: InkWell(
                onTap: () => setState(() => _tabIndex = 4),
                borderRadius: BorderRadius.circular(20),
                child: CircleAvatar(
                  radius: 17,
                  backgroundColor: UptimeTheme.teal600,
                  child: Text(
                    user.fullName.trim().isNotEmpty ? user.fullName.trim()[0].toUpperCase() : 'U',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildHomeTab(meta, user),
          _buildJobsTab(meta, user),
          _buildAssetsTab(meta),
          _buildSparesTab(meta, cart),
          _buildAccountTab(user, location, lang),
        ],
      ),
      floatingActionButton: _tabIndex == 0 && meta.code == 'AUTOMOBILE'
          ? FloatingActionButton.extended(
              backgroundColor: UptimeTheme.automobile,
              foregroundColor: Colors.white,
              onPressed: _triggerHighwaySos,
              icon: const Icon(Icons.sos_rounded),
              label: const Text('60s Highway SOS', style: TextStyle(fontWeight: FontWeight.w800)),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: UptimeTheme.teal100,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: UptimeTheme.teal700),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.engineering_outlined),
            selectedIcon: Icon(Icons.engineering_rounded, color: UptimeTheme.teal700),
            label: 'Jobs',
          ),
          const NavigationDestination(
            icon: Icon(Icons.memory_outlined),
            selectedIcon: Icon(Icons.memory_rounded, color: UptimeTheme.teal700),
            label: 'Assets',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cart.isNotEmpty,
              label: Text('${cart.length}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cart.isNotEmpty,
              label: Text('${cart.length}'),
              child: const Icon(Icons.shopping_bag_rounded, color: UptimeTheme.teal700),
            ),
            label: 'Spares',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: UptimeTheme.teal700),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  TechnicianCandidate _toCandidate(CatalogTechnician t, {double? computedScore}) {
    final score = computedScore ??
        computeDomainMatchScore(t, sector: t.sector, hasExactSkill: true).totalScore;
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
      matchScore: score,
      estimatedQuoteInr: t.baseRateInr.toDouble(),
      badges: t.badges,
    );
  }

  void _openMatchedTechniciansSheet(AtoZSpecialty item) {
    final matched = matchScoredTechniciansForSpecialty(item, limit: 4);
    final sectorColor = UptimeTheme.industryColor(item.sector);
    final sectorBg = UptimeTheme.industrySoftBg(item.sector);
    final weightLabel = item.sector == 'AUTOMOBILE'
        ? '60% Distance • 40% Skill'
        : (item.sector == 'ELECTRONICS' ? '35% Distance • 65% Skill' : '40% Distance • 60% Skill');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.94,
        minChildSize: 0.5,
        builder: (_, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(color: UptimeTheme.gray300, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(color: sectorBg, borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    '${item.letter} • ${item.sector}',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: sectorColor),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${item.nearbyCount} specialists nearby',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: UptimeTheme.teal700),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(item.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: UptimeTheme.dark)),
            const SizedBox(height: 4),
            Text(item.fixes, style: const TextStyle(fontSize: 13, color: UptimeTheme.gray700, height: 1.35)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _selectSector(item.sector);
                      _assetCtrl.text = item.title;
                      _symptomCtrl.text = item.fixes;
                      _runAiTriage(item.sector);
                      setState(() => _tabIndex = 1);
                    },
                    icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                    label: const Text('Free AI Triage', style: TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _selectSector(item.sector);
                      _startVideoConsult(item.sector);
                    },
                    icon: const Icon(Icons.videocam_rounded, size: 16),
                    label: const Text('₹199 Video', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'MATCHED VERIFIED TECHNICIANS (${matched.length})',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: UptimeTheme.gray500),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(color: UptimeTheme.amber50, borderRadius: BorderRadius.circular(8)),
                  child: Text(weightLabel,
                      style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: UptimeTheme.amber700)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (matched.isEmpty)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: UptimeTheme.amber50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: UptimeTheme.amber100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mandatory credential required: ${item.certification}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: UptimeTheme.amber700),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'No sample directory engineer currently carries this statutory licence. Tap Free AI Triage or submit a dispatch request for our compliance desk to assign a licensed specialist.',
                      style: TextStyle(fontSize: 11, color: UptimeTheme.gray700, height: 1.35),
                    ),
                  ],
                ),
              ),
            ...matched.map((entry) {
              final tech = entry.technician;
              final b = entry.breakdown;
              final initials = tech.fullName.split(' ').take(2).map((e) => e.isNotEmpty ? e[0] : '').join().toUpperCase();
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: UptimeTheme.gray200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: UptimeTheme.teal50,
                          child: Text(initials,
                              style: const TextStyle(color: UptimeTheme.teal700, fontWeight: FontWeight.w800, fontSize: 13)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(tech.fullName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                                  ),
                                  const SizedBox(width: 5),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: UptimeTheme.teal50, borderRadius: BorderRadius.circular(6)),
                                    child: Text('L${tech.verificationLevel}',
                                        style: const TextStyle(
                                            fontSize: 10, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
                                  ),
                                  const SizedBox(width: 5),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: UptimeTheme.amber50, borderRadius: BorderRadius.circular(6)),
                                    child: Text('${b.totalScore.toStringAsFixed(0)}% • ${b.weightProfile}',
                                        style: const TextStyle(
                                            fontSize: 9, fontWeight: FontWeight.w900, color: UptimeTheme.amber700)),
                                  ),
                                ],
                              ),
                              Text(tech.tradeTitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(FormatUtils.formatInr(tech.baseRateInr.toDouble()),
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                            const Text('base visit', style: TextStyle(fontSize: 10, color: UptimeTheme.gray500)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '★ ${tech.rating} (${tech.jobsCompleted} jobs) • ${tech.distanceKm} km • ${tech.etaMinutes} min ETA • ${tech.cluster}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: UptimeTheme.teal700),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _selectSector(item.sector);
                          _assetCtrl.text = item.title;
                          _symptomCtrl.text = item.fixes;
                          _bookTechnician(_toCandidate(tech), item.sector);
                        },
                        child: Text('Book ${tech.fullName} for ${item.title}',
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _openAtoZExplorerSheet(String initialSector) {
    String filterSector = initialSector;
    String filterLetter = 'ALL';
    final sheetSearchCtrl = TextEditingController();
    String sheetQuery = '';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final raw = sheetQuery.trim().isNotEmpty
              ? searchAtoZSpecialties(sheetQuery, sector: filterSector == 'ALL' ? null : filterSector, limit: 250)
              : (filterSector == 'ALL'
                  ? kAtoZSpecialties
                  : kAtoZSpecialties.where((e) => e.sector == filterSector).toList());
          final list = filterLetter == 'ALL' ? raw : raw.where((e) => e.letter == filterLetter).toList();

          return SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.88,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(color: UptimeTheme.gray300, borderRadius: BorderRadius.circular(2)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('A–Z Technician Finder (${kAtoZSpecialties.length})',
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                          IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close_rounded)),
                        ],
                      ),
                      TextField(
                        controller: sheetSearchCtrl,
                        onChanged: (v) => setSheet(() {
                          sheetQuery = v;
                          filterLetter = 'ALL';
                        }),
                        decoration: const InputDecoration(
                          isDense: true,
                          hintText: 'Type any machine, vehicle, or appliance...',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: ['ALL', 'INDUSTRIAL', 'AUTOMOBILE', 'ELECTRONICS'].map((s) {
                            final sel = filterSector == s;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(
                                  s == 'ALL' ? 'All (${kAtoZSpecialties.length})' : _metaFor(s).shortName,
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: sel ? Colors.white : UptimeTheme.dark),
                                ),
                                selected: sel,
                                selectedColor: UptimeTheme.teal600,
                                onSelected: (_) => setSheet(() => filterSector = s),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 32,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            'ALL',
                            ...'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split(''),
                          ].map((ch) {
                            final sel = filterLetter == ch;
                            return Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => setSheet(() => filterLetter = ch),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: sel ? UptimeTheme.teal600 : UptimeTheme.gray100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(ch,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: sel ? Colors.white : UptimeTheme.gray700,
                                      )),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(14),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final item = list[idx];
                      final accent = UptimeTheme.industryColor(item.sector);
                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          Navigator.pop(ctx);
                          _openMatchedTechniciansSheet(item);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: UptimeTheme.gray200),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: UptimeTheme.industrySoftBg(item.sector),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Text(item.letter,
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: accent)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                                    Text(item.fixes,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(FormatUtils.formatInr(item.baseRateInr.toDouble()),
                                      style: const TextStyle(
                                          fontSize: 12, fontWeight: FontWeight.w900, color: UptimeTheme.teal700)),
                                  Text('${item.nearbyCount} techs',
                                      style: const TextStyle(fontSize: 10, color: UptimeTheme.gray500)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── TAB 0: 3-PORTAL HOME COMMAND HUB (Guest-First Free Browse) ───────────
  Widget _buildHomeTab(_SectorMeta meta, OwnerUser? user) {
    final techsAsync = ref.watch(rankedTechniciansProvider(meta.code));
    final wikiArticles = ref.watch(wikiArticlesProvider);
    final liveSearchResults =
        _searchQuery.trim().isNotEmpty ? searchAtoZSpecialties(_searchQuery, limit: 8) : const <AtoZSpecialty>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 90),
      children: [
        // Guest Banner (Friendly, non-blocking)
        if (user == null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: UptimeTheme.teal50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: UptimeTheme.teal100),
            ),
            child: Row(
              children: [
                const Icon(Icons.explore_rounded, color: UptimeTheme.teal600, size: 18),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Guest Mode • Browse freely, sign in only to book.',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: UptimeTheme.teal900),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(52, 30),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => _requireAuthForService(
                    actionLabel: 'Sign in or create your UPTIME Owner account',
                    onAuthorized: () {},
                  ),
                  child: const Text('Sign In', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],

        // Live A-to-Z Machine / Vehicle / Electronics Search Bar (233 Specialties → Matched Technicians!)
        TextField(
          controller: _searchCtrl,
          onChanged: (v) => setState(() => _searchQuery = v),
          onSubmitted: (q) {
            final matches = searchAtoZSpecialties(q, limit: 1);
            if (matches.isNotEmpty) {
              _openMatchedTechniciansSheet(matches.first);
            } else if (q.trim().isNotEmpty) {
              _symptomCtrl.text = q.trim();
              setState(() => _tabIndex = 1);
            }
          },
          decoration: InputDecoration(
            isDense: true,
            hintText: meta.searchHint,
            hintStyle: const TextStyle(fontSize: 13, color: UptimeTheme.gray500),
            prefixIcon: const Icon(Icons.search_rounded, color: UptimeTheme.teal600),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close_rounded, color: UptimeTheme.gray500),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _searchQuery = '');
                    },
                  )
                : IconButton(
                    tooltip: 'Browse All 233 A–Z Specialties',
                    icon: const Icon(Icons.grid_view_rounded, color: UptimeTheme.teal600),
                    onPressed: () => _openAtoZExplorerSheet(meta.code),
                  ),
          ),
        ),
        if (liveSearchResults.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: UptimeTheme.teal600, width: 1.4),
              boxShadow: const [BoxShadow(color: Color(0x140F172A), blurRadius: 12, offset: Offset(0, 4))],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'A–Z MATCHES (${liveSearchResults.length}) — TAP TO VIEW TECHNICIANS',
                          style: const TextStyle(
                              fontSize: 10, fontWeight: FontWeight.w800, color: UptimeTheme.teal700, letterSpacing: 0.4),
                        ),
                        InkWell(
                          onTap: () => _openAtoZExplorerSheet('ALL'),
                          child: const Text('All 233 →',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  ...liveSearchResults.map((item) => ListTile(
                        dense: true,
                        leading: Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: UptimeTheme.industrySoftBg(item.sector),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(item.letter,
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w900, color: UptimeTheme.industryColor(item.sector))),
                        ),
                        title: Text(item.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                        subtitle: Text('${item.sector} • ${item.fixes}',
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(FormatUtils.formatInr(item.baseRateInr.toDouble()),
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: UptimeTheme.teal700)),
                            Text('${item.nearbyCount} techs',
                                style: const TextStyle(fontSize: 9, color: UptimeTheme.gray500)),
                          ],
                        ),
                        onTap: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                          _openMatchedTechniciansSheet(item);
                        },
                      )),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),

        // Explicit 3-Sector Portal Switcher: Industries | Automobile | Electronics
        const Text(
          'CHOOSE SERVICE SECTOR',
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.8, color: UptimeTheme.gray500),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: UptimeTheme.gray100,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: UptimeTheme.gray200),
          ),
          child: Row(
            children: ['INDUSTRIAL', 'AUTOMOBILE', 'ELECTRONICS'].map((code) {
              final item = _kSectors[code]!;
              final active = meta.code == code;
              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _selectSector(code),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                    decoration: BoxDecoration(
                      color: active ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: active ? Border.all(color: item.accent.withValues(alpha: 0.35)) : null,
                      boxShadow: active
                          ? const [BoxShadow(color: Color(0x0D0F172A), blurRadius: 8, offset: Offset(0, 2))]
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(item.icon, size: 19, color: active ? item.accent : UptimeTheme.gray500),
                        const SizedBox(height: 3),
                        Text(
                          item.shortName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                            color: active ? UptimeTheme.dark : UptimeTheme.gray500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 10),

        // Luminous Light-Theme Sector Hero Card (Zero dark black blocks!)
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            gradient: UptimeTheme.industryGradient(meta.code),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: meta.accent.withValues(alpha: 0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: meta.softBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: meta.accent.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      meta.badge.toUpperCase(),
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: meta.accent, letterSpacing: 0.5),
                    ),
                  ),
                  const Spacer(),
                  Icon(meta.icon, color: meta.accent, size: 24),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                meta.heroTitle,
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: UptimeTheme.dark, height: 1.2),
              ),
              const SizedBox(height: 6),
              Text(
                meta.heroSub,
                style: const TextStyle(fontSize: 13, color: UptimeTheme.gray700, height: 1.4),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: UptimeTheme.teal600,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        final list = techsAsync.valueOrNull;
                        if (list != null && list.isNotEmpty) {
                          _bookTechnician(list.first, meta.code);
                        } else {
                          setState(() => _tabIndex = 1);
                        }
                      },
                      icon: const Icon(Icons.flash_on_rounded, size: 18),
                      label: const Text('Book Technician'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: () {
                      _runAiTriage(meta.code);
                      setState(() => _tabIndex = 1);
                    },
                    child: const Text('Free AI Triage'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3-Path Quick Resolution Shortcuts (matching design-system/index.html S04)
        Row(
          children: [
            Expanded(
              child: _QuickShortcutCard(
                icon: Icons.auto_awesome_rounded,
                title: 'AI Triage',
                subtitle: 'Free diagnosis',
                color: UptimeTheme.industrial,
                bg: UptimeTheme.industrialBg,
                onTap: () {
                  _runAiTriage(meta.code);
                  setState(() => _tabIndex = 1);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickShortcutCard(
                icon: Icons.videocam_rounded,
                title: 'Video Call',
                subtitle: '₹199 consult',
                color: UptimeTheme.teal600,
                bg: UptimeTheme.teal50,
                onTap: () => _startVideoConsult(meta.code),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickShortcutCard(
                icon: Icons.handyman_rounded,
                title: 'On-Site Tech',
                subtitle: '18-min SLA',
                color: UptimeTheme.amber600,
                bg: UptimeTheme.amber50,
                onTap: () {
                  final list = techsAsync.valueOrNull;
                  if (list != null && list.isNotEmpty) {
                    _bookTechnician(list.first, meta.code);
                  } else {
                    setState(() => _tabIndex = 1);
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Top Service Categories Grid (Sector-Specific — 4 Cards!)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${meta.shortName} Service Categories',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: UptimeTheme.dark),
            ),
            TextButton(
              onPressed: () => _openAtoZExplorerSheet(meta.code),
              child: Text('See All ${kAtoZSpecialties.length} A–Z →',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: meta.categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.55,
          ),
          itemBuilder: (_, idx) {
            final cat = meta.categories[idx];
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                _assetCtrl.text = cat.title;
                _runAiTriage(meta.code);
                setState(() => _tabIndex = 1);
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: UptimeTheme.gray200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(color: cat.bg, borderRadius: BorderRadius.circular(10)),
                          child: Icon(cat.icon, color: cat.accent, size: 20),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(color: UptimeTheme.teal50, borderRadius: BorderRadius.circular(8)),
                          child: Text(cat.techCount,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: UptimeTheme.teal700)),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cat.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: UptimeTheme.dark)),
                        Text(cat.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),

        // Verified Master Engineers Nearby (Matching Active Sector)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verified ${meta.shortName} Engineers Nearby',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: UptimeTheme.dark),
                ),
                Text(
                  meta.code == 'AUTOMOBILE'
                      ? '60% Distance + 40% Skill • Fatigue-Restricted Excluded'
                      : (meta.code == 'ELECTRONICS'
                          ? '35% Distance + 65% Skill • Fatigue-Restricted Excluded'
                          : '40% Distance + 60% Skill • Fatigue-Restricted Excluded'),
                  style: const TextStyle(fontSize: 11, color: UptimeTheme.gray500),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: UptimeTheme.teal50, borderRadius: BorderRadius.circular(10)),
              child: const Text('24 Online',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        techsAsync.when(
          loading: () => const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator())),
          error: (e, _) => Text('Unable to load engineers: $e'),
          data: (techs) => Column(
            children: techs.take(3).map((tech) => _buildTechCard(tech, meta.code)).toList(),
          ),
        ),
        const SizedBox(height: 16),

        // Repair Wiki Spotlight
        if (wikiArticles.isNotEmpty) ...[
          const Text('Crowdsourced Repair Wiki',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: UptimeTheme.dark)),
          const SizedBox(height: 8),
          ...wikiArticles
              .where((w) => w.industry == meta.code || wikiArticles.indexOf(w) == 0)
              .take(2)
              .map((article) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: UptimeTheme.amber50, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.menu_book_rounded, color: UptimeTheme.amber600, size: 20),
                      ),
                      title: Text(article.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                      subtitle: Text('${article.authorTech} • ${article.readTime}',
                          style: const TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
                      trailing: const Icon(Icons.chevron_right_rounded, color: UptimeTheme.gray500),
                      onTap: () => _openWikiArticle(article),
                    ),
                  )),
        ],
      ],
    );
  }

  Widget _buildTechCard(TechnicianCandidate tech, String sectorCode) {
    final initials = tech.fullName.split(' ').take(2).map((e) => e.isNotEmpty ? e[0] : '').join().toUpperCase();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: UptimeTheme.gray200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: UptimeTheme.teal50,
                child: Text(initials,
                    style: const TextStyle(color: UptimeTheme.teal700, fontWeight: FontWeight.w800, fontSize: 14)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(tech.fullName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: UptimeTheme.teal50,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: UptimeTheme.teal100),
                          ),
                          child: Text('L${tech.verificationLevel}',
                              style: const TextStyle(
                                  fontSize: 10, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
                        ),
                      ],
                    ),
                    Text(tech.tradeTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: UptimeTheme.gray500)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 14, color: UptimeTheme.amber600),
                        Text(' ${tech.rating} (${tech.jobsCompleted}) • ',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                        Text('${tech.distanceKm} km • ${tech.etaMinutes} min ETA',
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w700, color: UptimeTheme.teal700)),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(FormatUtils.formatInr(tech.estimatedQuoteInr),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: UptimeTheme.dark)),
                  const Text('base visit', style: TextStyle(fontSize: 10, color: UptimeTheme.gray500)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: UptimeTheme.gray100),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: tech.badges
                      .take(2)
                      .map((b) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: UptimeTheme.gray100, borderRadius: BorderRadius.circular(8)),
                            child: Text(b, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(96, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                onPressed: () => _bookTechnician(tech, sectorCode),
                child: const Text('Book Now', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── TAB 1: AI FAULT TRIAGE & ACTIVE JOBS ─────────────────────────────────
  Widget _buildJobsTab(_SectorMeta meta, OwnerUser? user) {
    final jobsAsync = ref.watch(ownerJobsProvider);
    final techsAsync = ref.watch(rankedTechniciansProvider(meta.code));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        // AI Fault Triage Studio Card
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
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: UptimeTheme.teal50, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.auto_awesome_rounded, color: UptimeTheme.teal600, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Gemini AI Fault Triage (${meta.shortName})',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                        const Text('Free diagnosis • 3-Path resolution choice',
                            style: TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _assetCtrl,
                decoration: const InputDecoration(labelText: 'Machine / Vehicle / Appliance'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _symptomCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Fault Symptom or Alarm Code (Text)',
                  suffixIcon: IconButton(
                    tooltip: 'Clear symptom',
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    onPressed: () => setState(() {
                      _symptomCtrl.clear();
                      _triageRan = false;
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  ActionChip(
                    avatar: Icon(
                      Icons.photo_camera_outlined,
                      size: 16,
                      color: _attachedImageNote != null ? UptimeTheme.teal700 : UptimeTheme.gray700,
                    ),
                    label: Text(_attachedImageNote != null ? 'Photo ✓' : 'Photo'),
                    onPressed: _pickPhoto,
                  ),
                  ActionChip(
                    avatar: Icon(
                      Icons.mic_none_rounded,
                      size: 16,
                      color: _attachedVoiceNote != null ? UptimeTheme.teal700 : UptimeTheme.gray700,
                    ),
                    label: Text(_attachedVoiceNote != null ? 'Voice ✓' : 'Voice'),
                    onPressed: _pickVoiceAudio,
                  ),
                  ActionChip(
                    avatar: Icon(
                      Icons.videocam_outlined,
                      size: 16,
                      color: _attachedVideoNote != null ? UptimeTheme.teal700 : UptimeTheme.gray700,
                    ),
                    label: Text(_attachedVideoNote != null ? 'Video ✓' : 'Video'),
                    onPressed: _pickVideo,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ['NORMAL', 'HIGH', 'EMERGENCY'].map((u) {
                  final active = _urgency == u;
                  return ChoiceChip(
                    label: Text(u, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: active ? Colors.white : UptimeTheme.dark)),
                    selected: active,
                    selectedColor: u == 'EMERGENCY' ? UptimeTheme.automobile : UptimeTheme.teal600,
                    onSelected: (_) => setState(() => _urgency = u),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _triageBusy ? null : () => _runAiTriage(meta.code),
                  icon: _triageBusy
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.analytics_rounded, size: 18),
                  label: Text(_triageBusy ? 'Analyzing with Gemini AI...' : 'Run Free AI Diagnosis'),
                ),
              ),
              if (_triageRan) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: UptimeTheme.teal50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: UptimeTheme.teal100),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('AI ROOT CAUSE ESTIMATE (92% CONFIDENCE)',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
                      const SizedBox(height: 4),
                      Text(_aiCause, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      Text('Fair-Price Band: $_aiCostBand',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: UptimeTheme.amber700)),
                      const SizedBox(height: 6),
                      Text(_aiSafety, style: const TextStyle(fontSize: 11, color: UptimeTheme.gray700)),
                      if (_aiSolutions.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        const Text('AI RECOMMENDED SOLUTIONS',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
                        const SizedBox(height: 4),
                        ..._aiSolutions.asMap().entries.map(
                              (e) => Padding(
                                padding: const EdgeInsets.only(bottom: 3),
                                child: Text('${e.key + 1}. ${e.value}', style: const TextStyle(fontSize: 11, color: UptimeTheme.dark)),
                              ),
                            ),
                      ],
                      if (_negotiatedPriceInr != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: UptimeTheme.teal600),
                          ),
                          child: Text(
                            'AI Mediated Price Locked: ₹$_negotiatedPriceInr',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UptimeTheme.teal700),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      if (_aiMatchedTechs.isNotEmpty || (techsAsync.valueOrNull?.isNotEmpty ?? false)) ...[
                        const Text('MATCHED VERIFIED TECHNICIANS',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
                        const SizedBox(height: 4),
                        if (_aiMatchedTechs.isNotEmpty)
                          ..._aiMatchedTechs.map(
                            (t) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                '• ${t['fullName'] ?? 'Specialist'} (L${t['verificationLevel'] ?? 2} • ${t['distanceKm'] ?? '1.8'} km • Match ${t['score'] ?? 95}/100)',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                            ),
                          )
                        else
                          ...techsAsync.valueOrNull!.take(3).map(
                                (t) => Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    '• ${t.fullName} (L${t.verificationLevel} • ${t.distanceKm} km • Match ${t.matchScore}/100)',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _openNegotiationSheet(meta.code),
                              child: const Text('AI Negotiate ₹', style: TextStyle(fontSize: 11)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _startVideoConsult(meta.code),
                              child: const Text('₹199 Video', style: TextStyle(fontSize: 11)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                final list = techsAsync.valueOrNull;
                                if (list != null && list.isNotEmpty) {
                                  _bookTechnician(list.first, meta.code);
                                }
                              },
                              child: const Text('Dispatch', style: TextStyle(fontSize: 11)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Active & Past Bookings Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Your Service Bookings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            if (user == null)
              TextButton(
                onPressed: () => _requireAuthForService(
                  actionLabel: 'Sign in to sync your live bookings',
                  onAuthorized: () {},
                ),
                child: const Text('Sign in to Sync', style: TextStyle(fontWeight: FontWeight.w700, color: UptimeTheme.teal700)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        jobsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error loading jobs: $e'),
          data: (jobs) => Column(
            children: jobs.map((job) {
              final statusColor = UptimeTheme.statusColor(job.status);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: UptimeTheme.gray200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(job.jobNumber,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: UptimeTheme.gray500)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(job.status,
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: statusColor)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(job.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('Technician: ${job.technicianName} • ★ ${job.technicianRating}',
                        style: const TextStyle(fontSize: 12, color: UptimeTheme.gray500)),
                    const SizedBox(height: 10),
                    if (job.status == 'EN_ROUTE') ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: UptimeTheme.amber50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: UptimeTheme.amber100),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Arrival OTP (Share at gate)',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: UptimeTheme.amber700)),
                            Text(job.arrivalOtp,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 2, color: UptimeTheme.dark)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Escrow Total: ${FormatUtils.formatInr(job.totalAmount)}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: UptimeTheme.dark),
                        ),
                        if (job.status != 'COMPLETED')
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(126, 36),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            ),
                            onPressed: _paymentBusy
                                ? null
                                : () {
                                    _requireAuthForService(
                                      actionLabel: 'Pay ${FormatUtils.formatInr(job.totalAmount)} via Razorpay Escrow',
                                      onAuthorized: () {
                                        _executeRazorpayPayment(
                                          amountInr: job.totalAmount,
                                          description: 'UPTIME Escrow — ${job.jobNumber}',
                                          purpose: 'JOB_ESCROW',
                                          jobId: job.id,
                                          onVerified: (result) {
                                            ref.read(ownerJobsProvider.notifier).completeAndLockJob(job.id);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Paid via Razorpay (${result.paymentId}) • SHA-256 certificate sealed!',
                                                ),
                                                backgroundColor: UptimeTheme.teal600,
                                                behavior: SnackBarBehavior.floating,
                                              ),
                                            );
                                          },
                                        );
                                      },
                                    );
                                  },
                            child: Text(_paymentBusy ? 'Opening...' : 'Pay via Razorpay', style: const TextStyle(fontSize: 12)),
                          )
                        else
                          const Row(
                            children: [
                              Icon(Icons.verified_rounded, size: 16, color: UptimeTheme.success),
                              SizedBox(width: 4),
                              Text('SHA-256 Sealed',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UptimeTheme.success)),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ── TAB 2: DIGITAL TWIN ASSETS HUB ───────────────────────────────────────
  Widget _buildAssetsTab(_SectorMeta meta) {
    final assetsAsync = ref.watch(ownerAssetsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Digital Twin Asset Vault', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                Text('Machines, EV Fleet & Appliances Health Radar',
                    style: TextStyle(fontSize: 12, color: UptimeTheme.gray500)),
              ],
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(96, 40),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onPressed: _openAddAssetDialog,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Asset', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        assetsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error: $e'),
          data: (assets) => assets.isEmpty
              ? Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: UptimeTheme.gray200),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.precision_manufacturing_outlined, size: 40, color: UptimeTheme.teal600),
                      const SizedBox(height: 10),
                      const Text(
                        'No Assets Registered Yet',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Add your CNC machines, commercial vehicles, or HVAC/UPS units to track component health and book 1-tap service.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: UptimeTheme.gray500, height: 1.4),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: _openAddAssetDialog,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add First Asset'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: assets.map((asset) {
              final accent = UptimeTheme.industryColor(asset.category);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: UptimeTheme.gray200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: UptimeTheme.industrySoftBg(asset.category),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text('${asset.healthScore}%',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: accent)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(asset.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                              Text('${asset.category} • ${asset.modelNumber}',
                                  style: const TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: UptimeTheme.amber50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: UptimeTheme.amber100),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, size: 16, color: UptimeTheme.amber600),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(asset.silentKillerAlert,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: UptimeTheme.amber700)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...asset.components.take(2).map((c) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text('${c.name} (${c.telemetryReading})',
                                    style: const TextStyle(fontSize: 12, color: UptimeTheme.gray700)),
                              ),
                              Text('${c.healthPercent}%',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: c.status == 'WARNING' ? UptimeTheme.amber600 : UptimeTheme.teal700,
                                  )),
                            ],
                          ),
                        )),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ── TAB 3: OEM SPARE PARTS STORE & WIKI ──────────────────────────────────
  Widget _buildSparesTab(_SectorMeta meta, List<MarketplaceItem> cart) {
    final catalog = ref.watch(marketplaceCatalogProvider);
    final cartTotal = cart.fold<double>(0, (sum, item) => sum + item.priceInr);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        const Text('OEM Spare Parts Marketplace', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
        const Text('QR-Verified Parts • GST Input Credit • Site Express Delivery',
            style: TextStyle(fontSize: 12, color: UptimeTheme.gray500)),
        const SizedBox(height: 12),
        if (cart.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: UptimeTheme.teal50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: UptimeTheme.teal600),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${cart.length} item(s) in cart',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: UptimeTheme.teal900)),
                    Text(FormatUtils.formatInr(cartTotal),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: UptimeTheme.dark)),
                  ],
                ),
                ElevatedButton(
                  onPressed: _paymentBusy
                      ? null
                      : () {
                          final paidIds = cart.map((item) => item.id).toList(growable: false);
                          final paidTotal = cartTotal;
                          final paidCount = paidIds.length;
                          _requireAuthForService(
                            actionLabel: 'Pay ${FormatUtils.formatInr(paidTotal)} via Razorpay for OEM Spares',
                            onAuthorized: () {
                              _executeRazorpayPayment(
                                amountInr: paidTotal,
                                description: 'UPTIME OEM Spare Parts ($paidCount item${paidCount == 1 ? '' : 's'})',
                                purpose: 'SPARES_ORDER',
                                onVerified: (result) {
                                  ref.read(cartProvider.notifier).removePaidItems(paidIds);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Razorpay payment verified (${result.paymentId})! Spares dispatched.',
                                      ),
                                      backgroundColor: UptimeTheme.teal600,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                  child: Text(_paymentBusy ? 'Processing...' : 'Pay via Razorpay'),
                ),
              ],
            ),
          ),
        ],
        ...catalog.map((item) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: UptimeTheme.gray200),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: UptimeTheme.industrySoftBg(item.industry),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.inventory_2_rounded, color: UptimeTheme.industryColor(item.industry)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 2),
                        Text(item.compatibility,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(FormatUtils.formatInr(item.priceInr),
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w900, color: UptimeTheme.teal700)),
                            const SizedBox(width: 8),
                            Text('${item.warrantyMonths}m warranty',
                                style: const TextStyle(fontSize: 10, color: UptimeTheme.gray500)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(72, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                    onPressed: _paymentBusy
                        ? null
                        : () {
                            ref.read(cartProvider.notifier).addItem(item);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Added ${item.name} to cart'),
                                duration: const Duration(seconds: 1),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                    child: const Text('Add', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  void _openWarrantyAmcSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final activePlans = ref.watch(amcSubscriptionsProvider);
          final plans = const [
            ('Industrial CNC & Plant AMC', '₹4,999/yr • 4 preventive visits + 15-min SLA'),
            ('Commercial EV & Fleet AMC', '₹2,999/yr • Roadside SOS + BMS diagnostics'),
            ('Electronics & HVAC AMC', '₹1,499/yr • AC/UPS coil wash + PCB cover'),
          ];
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Warranty & Annual Maintenance (AMC)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                const Text('Every verified UPTIME repair includes a 30-day service warranty.',
                    style: TextStyle(fontSize: 12, color: UptimeTheme.gray500)),
                const SizedBox(height: 14),
                ...plans.map((p) {
                  final subscribed = activePlans.contains(p.$1);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: subscribed ? UptimeTheme.teal50 : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: subscribed ? UptimeTheme.teal600 : UptimeTheme.gray200),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.$1, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 2),
                              Text(p.$2, style: const TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: subscribed
                              ? null
                              : () {
                                  ref.read(amcSubscriptionsProvider.notifier).subscribe(p.$1);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Subscribed to ${p.$1}!'),
                                      backgroundColor: UptimeTheme.teal600,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                          child: Text(subscribed ? 'Active' : 'Activate'),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openWalletProPassSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final balance = ref.watch(walletBalanceProvider);
          final proActive = ref.watch(proPassActiveProvider);
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Wallet & UPTIME Pro Pass', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: UptimeTheme.teal50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: UptimeTheme.teal600),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('ESCROW WALLET BALANCE',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
                      const SizedBox(height: 4),
                      Text(FormatUtils.formatInr(balance),
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: UptimeTheme.dark)),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _requireAuthForService(
                            actionLabel: 'Add ₹1,000 to UPTIME Wallet via Razorpay',
                            onAuthorized: () {
                              _executeRazorpayPayment(
                                amountInr: 1000,
                                description: 'UPTIME Escrow Wallet Top-Up',
                                purpose: 'WALLET_TOPUP',
                                onVerified: (res) {
                                  ref.read(walletBalanceProvider.notifier).addFunds(1000);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('₹1,000 added to Wallet (${res.paymentId})!'),
                                      backgroundColor: UptimeTheme.teal600,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                        icon: const Icon(Icons.add_card_rounded, size: 18),
                        label: const Text('Add ₹1,000 via Razorpay'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: proActive ? UptimeTheme.amber50 : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: proActive ? UptimeTheme.amber600 : UptimeTheme.gray200),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('UPTIME Pro Pass', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                            SizedBox(height: 2),
                            Text('Priority 10-min dispatch + 0% convenience fee',
                                style: TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: proActive
                            ? null
                            : () {
                                ref.read(proPassActiveProvider.notifier).activate();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('UPTIME Pro Pass activated!'),
                                    backgroundColor: UptimeTheme.teal600,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                        child: Text(proActive ? 'Active' : 'Activate Pro'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openRepairWikiSheet() {
    final articles = ref.read(wikiArticlesProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.92,
        builder: (ctx, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            const Text('Crowdsourced Repair Wiki', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            const Text('Verified LOTO safety & troubleshooting steps from L3 engineers.',
                style: TextStyle(fontSize: 12, color: UptimeTheme.gray500)),
            const SizedBox(height: 14),
            ...articles.map((a) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: UptimeTheme.gray200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('${a.industry} • ${a.authorTech} • ${a.readTime}',
                          style: const TextStyle(fontSize: 11, color: UptimeTheme.teal700, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(a.summary, style: const TextStyle(fontSize: 12, color: UptimeTheme.gray700)),
                      const SizedBox(height: 8),
                      ...a.steps.map((s) => Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text('• $s', style: const TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
                          )),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  // ── TAB 4: ACCOUNT & SESSION MANAGEMENT ──────────────────────────────────
  Widget _buildAccountTab(OwnerUser? user, SelectedLocation location, String lang) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        if (user == null)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [UptimeTheme.teal50, Colors.white],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: UptimeTheme.teal100),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    UptimeBrandLogo(size: 46),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Welcome to UPTIME', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                          Text('Downtime ends here.', style: TextStyle(fontSize: 12, color: UptimeTheme.gray500)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'You are currently exploring in Guest Mode. Sign in once with real SMS OTP verification to book engineers, hold Razorpay escrow safely, and sync your equipment Digital Twins permanently.',
                  style: TextStyle(fontSize: 13, color: UptimeTheme.gray700, height: 1.45),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _requireAuthForService(
                          actionLabel: 'Sign in with your mobile number',
                          onAuthorized: () {},
                        ),
                        child: const Text('Sign In'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _requireAuthForService(
                          actionLabel: 'Create your UPTIME Owner account',
                          startInRegister: true,
                          onAuthorized: () {},
                        ),
                        child: const Text('Create Account'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: UptimeTheme.gray200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: UptimeTheme.teal600,
                      child: Text(
                        user.fullName.trim().isNotEmpty ? user.fullName.trim()[0].toUpperCase() : 'U',
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.fullName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                          Text('+91 ${user.phone}', style: const TextStyle(fontSize: 13, color: UptimeTheme.gray500)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: UptimeTheme.teal50, borderRadius: BorderRadius.circular(8)),
                            child: const Text('VERIFIED SESSION • STAY SIGNED IN',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: UptimeTheme.teal700)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: UptimeTheme.gray100),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatPill(
                        label: 'Escrow Wallet',
                        value: FormatUtils.formatInr(user.walletBalance),
                        color: UptimeTheme.teal700,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatPill(
                        label: 'CO₂ Saved',
                        value: '${user.carbonCreditsKg} kg',
                        color: UptimeTheme.amber700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 14, 16, 4),
                child: Text(
                  'PLATFORM SERVICES & FEATURES',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: UptimeTheme.gray500),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.verified_user_outlined, color: UptimeTheme.teal600),
                title: const Text('Warranty & AMC Plans', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text(
                  '${ref.watch(amcSubscriptionsProvider).length} active AMC plan(s) • 30-day repair warranty',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _openWarrantyAmcSheet,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.account_balance_wallet_outlined, color: UptimeTheme.teal600),
                title: const Text('Wallet & UPTIME Pro Pass', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text(
                  'Balance: ${FormatUtils.formatInr(ref.watch(walletBalanceProvider))} • ${ref.watch(proPassActiveProvider) ? 'Pro Pass Active' : 'Upgrade to Pro'}',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _openWalletProPassSheet,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.menu_book_outlined, color: UptimeTheme.amber600),
                title: const Text('Repair Wiki', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: const Text('Verified LOTO & troubleshooting guides', style: TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _openRepairWikiSheet,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.precision_manufacturing_outlined, color: UptimeTheme.teal600),
                title: const Text('Digital Twin Asset Vault', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text(
                  '${ref.watch(ownerAssetsProvider).valueOrNull?.length ?? 0} registered asset(s)',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => setState(() => _tabIndex = 2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.location_on_outlined, color: UptimeTheme.teal600),
                title: const Text('Active Facility Address', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text(location.label, style: const TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _openLocationPicker,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.translate_rounded, color: UptimeTheme.teal600),
                title: const Text('App Language', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text(lang, style: const TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _cycleLanguage,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.cloud_done_outlined, color: UptimeTheme.teal600),
                title: const Text('Cloud API Server', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text(AppConfig.apiUrl, style: const TextStyle(fontSize: 11)),
              ),
            ],
          ),
        ),
        if (user != null) ...[
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: UptimeTheme.danger,
                side: const BorderSide(color: UptimeTheme.danger),
              ),
              onPressed: () async {
                await ref.read(ownerAuthProvider.notifier).logout();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Signed out. You can still browse in Guest Mode.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Sign Out'),
            ),
          ),
        ],
      ],
    );
  }

  void _openWikiArticle(WikiArticleItem article) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(article.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text('${article.authorTech} • ${article.readTime} • ${article.helpfulCount} helpful',
                style: const TextStyle(fontSize: 12, color: UptimeTheme.gray500)),
            const SizedBox(height: 12),
            Text(article.summary, style: const TextStyle(fontSize: 13, height: 1.4)),
            const SizedBox(height: 12),
            ...article.steps.asMap().entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: UptimeTheme.teal100,
                        child: Text('${e.key + 1}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: UptimeTheme.teal900)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(e.value, style: const TextStyle(fontSize: 13))),
                    ],
                  ),
                )),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Got It'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickShortcutCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  const _QuickShortcutCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: UptimeTheme.gray200),
        ),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
            Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: UptimeTheme.gray500)),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatPill({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: UptimeTheme.gray50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: UptimeTheme.gray200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: color)),
        ],
      ),
    );
  }
}

// ── SERVICE-TRIGGERED REAL BACKEND OTP AUTH BOTTOM SHEET ───────────────────
class _OwnerServiceAuthSheet extends ConsumerStatefulWidget {
  final String actionLabel;
  final String initialSector;
  final bool startInRegister;

  const _OwnerServiceAuthSheet({
    required this.actionLabel,
    required this.initialSector,
    this.startInRegister = false,
  });

  @override
  ConsumerState<_OwnerServiceAuthSheet> createState() => _OwnerServiceAuthSheetState();
}

class _OwnerServiceAuthSheetState extends ConsumerState<_OwnerServiceAuthSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  late bool _isRegister;
  late String _sector;
  bool _otpSent = false;
  bool _sendingOtp = false;
  bool _verifying = false;
  bool _acceptedTerms = false;
  String? _errorMsg;
  String? _infoMsg;

  void _openOwnerLegalDialog({required bool privacy}) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          privacy ? 'Privacy Policy (DPDP Act 2023)' : 'UPTIME Owner Terms & Conditions',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
        content: SingleChildScrollView(
          child: Text(
            privacy
                ? 'UPTIME complies with India\'s Digital Personal Data Protection (DPDP) Act 2023.\n\n'
                    '1. Mobile numbers are verified via single-use BCrypt-hashed SMS OTP.\n'
                    '2. Location data is used solely for 40/60 (Industrial), 60/40 (Automobile), and 35/65 (Electronics) technician dispatch matching and 500m arrival geofence verification.\n'
                    '3. You can sign out or request data deletion at any time from Account settings.'
                : 'By signing in or creating an UPTIME Owner account, you agree to:\n\n'
                    '1. 100% Razorpay Escrow Protection: Service payments are held safely in escrow and released only after repair completion.\n'
                    '2. Dual-Factor Arrival Verification: Share your 6-digit gate OTP only after the verified technician arrives on-site.\n'
                    '3. 30-Day Repair Warranty & 18% GST ITC invoices issued automatically on every verified job.\n'
                    '4. High-voltage (415V) and boiler jobs require safe plant access and LOTO isolation.',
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
                if (_errorMsg != null && _errorMsg!.contains('Terms')) _errorMsg = null;
              });
              Navigator.pop(ctx);
            },
            child: const Text('I Agree'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _isRegister = widget.startInRegister;
    _sector = widget.initialSector;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSendOtp() async {
    setState(() {
      _errorMsg = null;
      _infoMsg = null;
    });
    if (!_acceptedTerms) {
      setState(() => _errorMsg = 'Please accept the Terms & Conditions and Privacy Policy to continue.');
      return;
    }
    if (_isRegister && _nameCtrl.text.trim().length < 2) {
      setState(() => _errorMsg = 'Enter your full name or company name first.');
      return;
    }
    final phone = _phoneCtrl.text.trim();
    if (!LiveOwnerAuthApi.isValidIndianMobile(phone)) {
      setState(() => _errorMsg = 'Enter a valid 10-digit Indian mobile number (starts with 6-9).');
      return;
    }
    setState(() => _sendingOtp = true);
    try {
      final msg = await ref.read(ownerAuthProvider.notifier).sendOtp(
            phone,
            purpose: _isRegister ? 'SIGNUP' : 'LOGIN',
          );
      if (!mounted) return;
      setState(() {
        _otpSent = true;
        _infoMsg = '$msg. Enter the 6-digit OTP sent to +91 ${LiveOwnerAuthApi.normalizePhone(phone)}.';
      });
    } on AuthApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMsg = 'Unable to send OTP right now. Check your internet connection.');
    } finally {
      if (mounted) setState(() => _sendingOtp = false);
    }
  }

  Future<void> _handleVerifyOtp() async {
    setState(() => _errorMsg = null);
    final phone = _phoneCtrl.text.trim();
    final otp = _otpCtrl.text.trim();
    if (!_otpSent) {
      setState(() => _errorMsg = 'Please tap Send OTP first before verifying.');
      return;
    }
    if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
      setState(() => _errorMsg = 'Enter the exact 6-digit OTP sent to your mobile.');
      return;
    }
    if (_isRegister && _nameCtrl.text.trim().length < 2) {
      setState(() => _errorMsg = 'Enter your full name or company name to register.');
      return;
    }
    setState(() => _verifying = true);
    try {
      final notifier = ref.read(ownerAuthProvider.notifier);
      final OwnerUser user = _isRegister
          ? await notifier.signup(
              phone: phone,
              otp: otp,
              fullName: _nameCtrl.text.trim(),
              industryPreference: _sector,
            )
          : await notifier.verifyOtp(
              phone: phone,
              otp: otp,
              industryPreference: _sector,
            );
      if (!mounted) return;
      Navigator.of(context).pop(user);
    } on AuthApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMsg = 'Verification failed. Check your OTP and try again.');
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return PopScope(
      canPop: !_verifying,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        padding: EdgeInsets.fromLTRB(20, 14, 20, bottomInset + 20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(color: UptimeTheme.gray300, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const UptimeBrandLogo(size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Owner Verification',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: UptimeTheme.dark)),
                          Text(widget.actionLabel,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, color: UptimeTheme.gray500)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: _verifying ? null : () => Navigator.of(context).pop(null),
                      icon: const Icon(Icons.close_rounded, color: UptimeTheme.gray500),
                    ),
                  ],
                ),
              const SizedBox(height: 14),
              // Sign In / Create Account Switcher
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: UptimeTheme.gray100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setState(() {
                          _isRegister = false;
                          _otpSent = false;
                          _otpCtrl.clear();
                          _errorMsg = null;
                          _infoMsg = null;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: !_isRegister ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text('Sign In',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: !_isRegister ? UptimeTheme.teal700 : UptimeTheme.gray500,
                              )),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setState(() {
                          _isRegister = true;
                          _otpSent = false;
                          _otpCtrl.clear();
                          _errorMsg = null;
                          _infoMsg = null;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: _isRegister ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text('New Account',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: _isRegister ? UptimeTheme.teal700 : UptimeTheme.gray500,
                              )),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (_isRegister) ...[
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full Name or Plant / Company Name',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _sector,
                  decoration: const InputDecoration(
                    labelText: 'Primary Service Sector',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'INDUSTRIAL', child: Text('Industrial Machinery')),
                    DropdownMenuItem(value: 'AUTOMOBILE', child: Text('Automobile & EV Fleet')),
                    DropdownMenuItem(value: 'ELECTRONICS', child: Text('Electronics & HVAC')),
                    DropdownMenuItem(value: 'ALL', child: Text('All Three (Industries, Auto & Electronics)')),
                  ],
                  onChanged: (v) => setState(() => _sector = v ?? 'INDUSTRIAL'),
                ),
                const SizedBox(height: 10),
              ],
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: '10-Digit Mobile Number',
                  prefixText: '+91 ',
                  counterText: '',
                  prefixIcon: Icon(Icons.phone_android_rounded),
                  helperText: 'Verified via live SMS OTP — stays signed in on this device.',
                ),
              ),
              const SizedBox(height: 10),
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
                        key: const Key('owner_terms_checkbox'),
                        value: _acceptedTerms,
                        activeColor: UptimeTheme.teal600,
                        visualDensity: VisualDensity.compact,
                        onChanged: (v) => setState(() {
                          _acceptedTerms = v ?? false;
                          if (_acceptedTerms && _errorMsg != null && _errorMsg!.contains('Terms')) {
                            _errorMsg = null;
                          }
                        }),
                      ),
                      Expanded(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text('I agree to ', style: TextStyle(fontSize: 11, color: UptimeTheme.gray700)),
                            InkWell(
                              onTap: () => _openOwnerLegalDialog(privacy: false),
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
                              onTap: () => _openOwnerLegalDialog(privacy: true),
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
                            const Text(' (DPDP 2023)', style: TextStyle(fontSize: 11, color: UptimeTheme.gray500)),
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
                TextFormField(
                  controller: _otpCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: InputDecoration(
                    labelText: 'Enter 6-Digit SMS OTP',
                    counterText: '',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: TextButton(
                      onPressed: _sendingOtp ? null : _handleSendOtp,
                      child: const Text('Resend', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _verifying ? null : _handleVerifyOtp,
                    child: _verifying
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                          )
                        : Text(_isRegister ? 'Verify OTP & Create Account' : 'Verify OTP & Continue'),
                  ),
                ),
              ],
              if (_infoMsg != null) ...[
                const SizedBox(height: 10),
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
                        child: Text(_infoMsg!,
                            style: const TextStyle(fontSize: 12, color: UptimeTheme.teal900, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ],
              if (_errorMsg != null) ...[
                const SizedBox(height: 10),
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
                        child: Text(_errorMsg!,
                            style: const TextStyle(fontSize: 12, color: UptimeTheme.danger, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: _verifying ? null : () => Navigator.of(context).pop(null),
                  child: const Text('Continue browsing as Guest',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: UptimeTheme.gray500)),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
