// AUTO-GENERATED from docs/UPTIME_*_Technicians_AtoZ.md (233 specialties A-Z + 21 verified technicians)

class AtoZSpecialty {
  final String id;
  final String letter;
  final String sector; // INDUSTRIAL | AUTOMOBILE | ELECTRONICS
  final String title;
  final String fixes;
  final String industryContext;
  final String certification;
  final String tag;
  final int baseRateInr;
  final int nearbyCount;

  const AtoZSpecialty({
    required this.id,
    required this.letter,
    required this.sector,
    required this.title,
    required this.fixes,
    required this.industryContext,
    required this.certification,
    required this.tag,
    required this.baseRateInr,
    required this.nearbyCount,
  });
}

class CatalogTechnician {
  final int id;
  final String fullName;
  final String sector;
  final String tradeTitle;
  final String cluster;
  final int verificationLevel;
  final double rating;
  final int jobsCompleted;
  final int experienceYears;
  final double distanceKm;
  final int etaMinutes;
  final int baseRateInr;
  final List<String> badges;
  final List<String> keywords;

  const CatalogTechnician({
    required this.id,
    required this.fullName,
    required this.sector,
    required this.tradeTitle,
    required this.cluster,
    required this.verificationLevel,
    required this.rating,
    required this.jobsCompleted,
    required this.experienceYears,
    required this.distanceKm,
    required this.etaMinutes,
    required this.baseRateInr,
    required this.badges,
    required this.keywords,
  });
}

const List<AtoZSpecialty> kAtoZSpecialties = [
  AtoZSpecialty(id: 'IND-industrial_ac_repair', letter: 'A', sector: 'INDUSTRIAL', title: 'AC Mechanic (Industrial)', fixes: 'Industrial air conditioning systems, chillers, cooling towers, VRF systems', industryContext: 'Factories, warehouses, server rooms', certification: '', tag: 'industrial_ac_repair', baseRateInr: 850, nearbyCount: 48),
  AtoZSpecialty(id: 'IND-plc_automation', letter: 'A', sector: 'INDUSTRIAL', title: 'Automation Technician', fixes: 'PLC systems, automation panels, conveyor automation, robotic arms', industryContext: 'Automotive, Electronics mfg, FMCG', certification: '', tag: 'plc_automation', baseRateInr: 850, nearbyCount: 39),
  AtoZSpecialty(id: 'IND-welding_repair', letter: 'A', sector: 'INDUSTRIAL', title: 'Arc Welder', fixes: 'Metal joins, cracks in machines, structural repairs in factory', industryContext: 'Fabrication, Heavy machinery, Steel', certification: '', tag: 'welding_repair', baseRateInr: 850, nearbyCount: 44),
  AtoZSpecialty(id: 'IND-bearing_replacement', letter: 'B', sector: 'INDUSTRIAL', title: 'Bearing Specialist', fixes: 'All types of bearings — ball, roller, thrust, needle, tapered', industryContext: 'Motors, pumps, conveyors, gearboxes', certification: '', tag: 'bearing_replacement', baseRateInr: 850, nearbyCount: 30),
  AtoZSpecialty(id: 'IND-boiler_repair', letter: 'B', sector: 'INDUSTRIAL', title: 'Boiler Technician', fixes: 'Steam boilers, pressure vessels, safety valves, water treatment', industryContext: 'Textile, Food processing, Chemical', certification: 'IBR (Indian Boiler Regulations) must', tag: 'boiler_repair', baseRateInr: 1450, nearbyCount: 27),
  AtoZSpecialty(id: 'IND-conveyor_repair', letter: 'B', sector: 'INDUSTRIAL', title: 'Belt & Conveyor Mechanic', fixes: 'Conveyor belts, pulleys, idlers, belt tensioning, tracking', industryContext: 'Mining, Cement, Food processing', certification: '', tag: 'conveyor_repair', baseRateInr: 850, nearbyCount: 48),
  AtoZSpecialty(id: 'IND-cnc_machine_repair', letter: 'C', sector: 'INDUSTRIAL', title: 'CNC Operator / Technician', fixes: 'CNC lathes, CNC milling machines, machining centres, spindles', industryContext: 'Auto components, Engineering goods', certification: '', tag: 'cnc_machine_repair', baseRateInr: 1450, nearbyCount: 51),
  AtoZSpecialty(id: 'IND-compressor_repair', letter: 'C', sector: 'INDUSTRIAL', title: 'Compressor Technician', fixes: 'Air compressors (piston, screw, centrifugal), compressed air systems, dryers', industryContext: 'Factories (all types use compressors)', certification: '', tag: 'compressor_repair', baseRateInr: 850, nearbyCount: 39),
  AtoZSpecialty(id: 'IND-crane_hoist_repair', letter: 'C', sector: 'INDUSTRIAL', title: 'Crane / Hoist Mechanic', fixes: 'Overhead cranes, hoists, chain pulley blocks, wire rope systems', industryContext: 'Heavy engineering, Steel plants, Foundries', certification: 'Crane operator licence (some states)', tag: 'crane_hoist_repair', baseRateInr: 850, nearbyCount: 42),
  AtoZSpecialty(id: 'IND-control_panel_repair', letter: 'C', sector: 'INDUSTRIAL', title: 'Control Panel Technician', fixes: 'Electrical control panels, MCBs, contactors, relays, VFDs, starters', industryContext: 'All manufacturing industries', certification: '', tag: 'control_panel_repair', baseRateInr: 850, nearbyCount: 48),
  AtoZSpecialty(id: 'IND-diesel_engine_repair', letter: 'D', sector: 'INDUSTRIAL', title: 'Diesel Engine Mechanic', fixes: 'Diesel engines, DG sets, diesel pumps, generator sets', industryContext: 'Factories (backup power), Agriculture', certification: '', tag: 'diesel_engine_repair', baseRateInr: 850, nearbyCount: 42),
  AtoZSpecialty(id: 'IND-die_tool_repair', letter: 'D', sector: 'INDUSTRIAL', title: 'Die & Tool Maker', fixes: 'Press dies, moulds, jigs, fixtures, stamping tools, cutting tools', industryContext: 'Auto components, Press shops', certification: '', tag: 'die_tool_repair', baseRateInr: 850, nearbyCount: 24),
  AtoZSpecialty(id: 'IND-dg_set_repair', letter: 'D', sector: 'INDUSTRIAL', title: 'DG Set Technician', fixes: 'Diesel generator sets (5kVA–2000kVA), AMF panels, synchronisation', industryContext: 'All industries (backup power)', certification: '', tag: 'dg_set_repair', baseRateInr: 850, nearbyCount: 27),
  AtoZSpecialty(id: 'IND-electrical_maintenance', letter: 'E', sector: 'INDUSTRIAL', title: 'Electrical Maintenance Technician', fixes: 'Motors, wiring, panels, switches, lighting, power distribution', industryContext: 'ALL industries (most common type)', certification: '', tag: 'electrical_maintenance', baseRateInr: 850, nearbyCount: 37),
  AtoZSpecialty(id: 'IND-electroplating_repair', letter: 'E', sector: 'INDUSTRIAL', title: 'Electroplating Technician', fixes: 'Electroplating tanks, rectifiers, plating solutions, electrode systems', industryContext: 'Auto ancillary, Jewellery, Hardware', certification: '', tag: 'electroplating_repair', baseRateInr: 850, nearbyCount: 51),
  AtoZSpecialty(id: 'IND-emi_emc_repair', letter: 'E', sector: 'INDUSTRIAL', title: 'EMI/EMC Technician', fixes: 'Electromagnetic interference issues, shielding, grounding, filter circuits', industryContext: 'Electronics mfg, Defence, Telecom', certification: '', tag: 'emi_emc_repair', baseRateInr: 850, nearbyCount: 30),
  AtoZSpecialty(id: 'IND-mechanical_fitting', letter: 'F', sector: 'INDUSTRIAL', title: 'Fitter (Mechanical)', fixes: 'Machine assembly, alignment, coupling, shaft, pulley, key joints', industryContext: 'ALL manufacturing (most fundamental)', certification: '', tag: 'mechanical_fitting', baseRateInr: 850, nearbyCount: 33),
  AtoZSpecialty(id: 'IND-forklift_repair', letter: 'F', sector: 'INDUSTRIAL', title: 'Forklift Mechanic', fixes: 'Forklift trucks (electric/diesel), hydraulic systems, mast assembly', industryContext: 'Warehouses, Logistics, Cold storage', certification: '', tag: 'forklift_repair', baseRateInr: 850, nearbyCount: 27),
  AtoZSpecialty(id: 'IND-furnace_repair', letter: 'F', sector: 'INDUSTRIAL', title: 'Furnace Technician', fixes: 'Industrial furnaces, kilns, ovens, refractory lining, burner systems', industryContext: 'Steel, Foundry, Ceramics, Heat treatment', certification: '', tag: 'furnace_repair', baseRateInr: 850, nearbyCount: 30),
  AtoZSpecialty(id: 'IND-hydraulic_pneumatic_repair', letter: 'F', sector: 'INDUSTRIAL', title: 'Fluid Power Technician (Hydraulics & Pneumatics)', fixes: 'Hydraulic cylinders, pumps, valves, pneumatic actuators, solenoid valves', industryContext: 'Press shops, Injection moulding, CNC', certification: '', tag: 'hydraulic_pneumatic_repair', baseRateInr: 850, nearbyCount: 44),
  AtoZSpecialty(id: 'IND-gearbox_repair', letter: 'G', sector: 'INDUSTRIAL', title: 'Gear Box Mechanic', fixes: 'Industrial gear boxes (helical, worm, bevel, planetary), gear drives', industryContext: 'Conveyors, Cranes, Heavy machinery', certification: '', tag: 'gearbox_repair', baseRateInr: 850, nearbyCount: 27),
  AtoZSpecialty(id: 'IND-generator_repair', letter: 'G', sector: 'INDUSTRIAL', title: 'Generator Mechanic', fixes: 'AC/DC generators, alternators, generator sets, winding', industryContext: 'All industries', certification: '', tag: 'generator_repair', baseRateInr: 850, nearbyCount: 30),
  AtoZSpecialty(id: 'IND-grinding_machine_repair', letter: 'G', sector: 'INDUSTRIAL', title: 'Grinder / Surface Grinder Operator', fixes: 'Surface grinding machines, cylindrical grinders, tool grinders', industryContext: 'Tool rooms, Precision engineering', certification: '', tag: 'grinding_machine_repair', baseRateInr: 850, nearbyCount: 40),
  AtoZSpecialty(id: 'IND-hvac_industrial', letter: 'H', sector: 'INDUSTRIAL', title: 'HVAC Technician (Industrial)', fixes: 'Large-scale HVAC systems, industrial chillers, cooling towers, AHUs (Air Handling Units)', industryContext: 'Pharmaceuticals, Food, IT parks, Hospitals', certification: '', tag: 'hvac_industrial', baseRateInr: 850, nearbyCount: 22),
  AtoZSpecialty(id: 'IND-heat_treatment_repair', letter: 'H', sector: 'INDUSTRIAL', title: 'Heat Treatment Technician', fixes: 'Heat treatment furnaces, quenching tanks, tempering ovens', industryContext: 'Auto components, Tool manufacturing', certification: '', tag: 'heat_treatment_repair', baseRateInr: 850, nearbyCount: 51),
  AtoZSpecialty(id: 'IND-hydraulic_press_repair', letter: 'H', sector: 'INDUSTRIAL', title: 'Hydraulic Press Mechanic', fixes: 'Hydraulic press machines (20T–500T), cylinders, seals, pumps, valves', industryContext: 'Auto parts, Sheet metal, Rubber, Plastics', certification: '', tag: 'hydraulic_press_repair', baseRateInr: 850, nearbyCount: 48),
  AtoZSpecialty(id: 'IND-injection_moulding_repair', letter: 'I', sector: 'INDUSTRIAL', title: 'Injection Moulding Technician', fixes: 'Plastic injection moulding machines, hot runners, moulds, clamping systems', industryContext: 'Plastics, Auto ancillary, Packaging', certification: '', tag: 'injection_moulding_repair', baseRateInr: 850, nearbyCount: 25),
  AtoZSpecialty(id: 'IND-instrumentation_calibration', letter: 'I', sector: 'INDUSTRIAL', title: 'Instrumentation Technician', fixes: 'Flow meters, pressure transmitters, level sensors, temperature sensors, control loops, calibration', industryContext: 'Oil & Gas, Chemical, Pharma, Power plants', certification: '', tag: 'instrumentation_calibration', baseRateInr: 850, nearbyCount: 16),
  AtoZSpecialty(id: 'IND-industrial_electrical', letter: 'I', sector: 'INDUSTRIAL', title: 'Industrial Electrician', fixes: 'Industrial wiring, transformers, HT/LT panels, substation equipment', industryContext: 'All large industries', certification: '', tag: 'industrial_electrical', baseRateInr: 850, nearbyCount: 42),
  AtoZSpecialty(id: 'IND-motor_repair', letter: 'I', sector: 'INDUSTRIAL', title: 'Induction Motor Technician', fixes: 'AC induction motors (0.5HP–500HP), rewinding, bearing replacement', industryContext: 'All industries (motors are everywhere)', certification: '', tag: 'motor_repair', baseRateInr: 850, nearbyCount: 16),
  AtoZSpecialty(id: 'IND-jig_fixture_repair', letter: 'J', sector: 'INDUSTRIAL', title: 'Jig & Fixture Maker', fixes: 'Manufacturing jigs, fixtures, checking gauges, welding fixtures', industryContext: 'Auto, Aerospace, General engineering', certification: '', tag: 'jig_fixture_repair', baseRateInr: 850, nearbyCount: 33),
  AtoZSpecialty(id: 'IND-kiln_repair', letter: 'K', sector: 'INDUSTRIAL', title: 'Kiln Operator / Technician', fixes: 'Rotary kilns, tunnel kilns, bell kilns, burner systems', industryContext: 'Cement, Ceramics, Lime, Refractory', certification: '', tag: 'kiln_repair', baseRateInr: 850, nearbyCount: 16),
  AtoZSpecialty(id: 'IND-laser_machine_repair', letter: 'L', sector: 'INDUSTRIAL', title: 'Laser Machine Technician', fixes: 'Laser cutting machines, laser marking systems, optics', industryContext: 'Sheet metal, Jewellery, Auto, Signage', certification: '', tag: 'laser_machine_repair', baseRateInr: 1450, nearbyCount: 48),
  AtoZSpecialty(id: 'IND-lathe_machine_repair', letter: 'L', sector: 'INDUSTRIAL', title: 'Lathe Machine Operator / Mechanic', fixes: 'Centre lathes, turret lathes, CNC lathes, capstan lathes', industryContext: 'General engineering, Auto components', certification: '', tag: 'lathe_machine_repair', baseRateInr: 850, nearbyCount: 37),
  AtoZSpecialty(id: 'IND-lubrication_maintenance', letter: 'L', sector: 'INDUSTRIAL', title: 'Lubrication Technician', fixes: 'Centralised lubrication systems, oil pumps, grease points, filters', industryContext: 'All heavy industries', certification: '', tag: 'lubrication_maintenance', baseRateInr: 850, nearbyCount: 42),
  AtoZSpecialty(id: 'IND-machinist_general', letter: 'M', sector: 'INDUSTRIAL', title: 'Machinist', fixes: 'All machine tools — lathe, milling, drilling, boring, grinding machines', industryContext: 'All engineering manufacturing', certification: '', tag: 'machinist_general', baseRateInr: 850, nearbyCount: 41),
  AtoZSpecialty(id: 'IND-motor_winding', letter: 'M', sector: 'INDUSTRIAL', title: 'Motor Winding Technician', fixes: 'Single/three phase motor rewinding, transformer rewinding, coil winding', industryContext: 'All industries (motor repair shops)', certification: '', tag: 'motor_winding', baseRateInr: 850, nearbyCount: 48),
  AtoZSpecialty(id: 'IND-mig_tig_welding', letter: 'M', sector: 'INDUSTRIAL', title: 'MIG/TIG Welder', fixes: 'Precision welding, stainless steel, aluminium, thin sheets', industryContext: 'Auto, Aerospace, Food processing', certification: '', tag: 'mig_tig_welding', baseRateInr: 850, nearbyCount: 18),
  AtoZSpecialty(id: 'IND-milling_machine_repair', letter: 'M', sector: 'INDUSTRIAL', title: 'Milling Machine Mechanic', fixes: 'Horizontal/vertical milling machines, CNC mills, machining centres', industryContext: 'Tool rooms, Auto, General engineering', certification: '', tag: 'milling_machine_repair', baseRateInr: 850, nearbyCount: 48),
  AtoZSpecialty(id: 'IND-ndt_inspection', letter: 'N', sector: 'INDUSTRIAL', title: 'NDT Technician (Non-Destructive Testing)', fixes: 'Welds, castings, forgings, pipes, pressure vessels', industryContext: 'Oil & Gas, Power plants, Aerospace', certification: 'ASNT Level II (UT, MT, PT, RT)', tag: 'ndt_inspection', baseRateInr: 1450, nearbyCount: 20),
  AtoZSpecialty(id: 'IND-oil_lubrication', letter: 'O', sector: 'INDUSTRIAL', title: 'Oil & Lubrication Engineer', fixes: 'Oil filtration systems, hydraulic oil analysis, oil contamination issues', industryContext: 'Heavy manufacturing, Power plants', certification: '', tag: 'oil_lubrication', baseRateInr: 850, nearbyCount: 16),
  AtoZSpecialty(id: 'IND-crane_electrical_repair', letter: 'O', sector: 'INDUSTRIAL', title: 'Overhead Crane Electrician', fixes: 'Crane electrical systems, pendant controls, limit switches, conductor bars, motors', industryContext: 'Steel plants, Heavy engineering', certification: '', tag: 'crane_electrical_repair', baseRateInr: 850, nearbyCount: 16),
  AtoZSpecialty(id: 'IND-plc_scada_repair', letter: 'P', sector: 'INDUSTRIAL', title: 'PLC Technician', fixes: 'Programmable Logic Controllers, SCADA systems, HMI panels, automation faults', industryContext: 'Auto, FMCG, Pharmaceutical, Chemical', certification: '', tag: 'plc_scada_repair', baseRateInr: 1450, nearbyCount: 18),
  AtoZSpecialty(id: 'IND-pump_repair', letter: 'P', sector: 'INDUSTRIAL', title: 'Pump Mechanic', fixes: 'Centrifugal pumps, submersible pumps, gear pumps, diaphragm pumps', industryContext: 'Chemical, Water treatment, Textile', certification: '', tag: 'pump_repair', baseRateInr: 850, nearbyCount: 15),
  AtoZSpecialty(id: 'IND-industrial_piping', letter: 'P', sector: 'INDUSTRIAL', title: 'Pipe Fitter / Plumber (Industrial)', fixes: 'Industrial piping, steam pipes, compressed air lines, chemical pipes', industryContext: 'Chemical, Oil & Gas, Pharma, Textile', certification: '', tag: 'industrial_piping', baseRateInr: 850, nearbyCount: 40),
  AtoZSpecialty(id: 'IND-press_machine_repair', letter: 'P', sector: 'INDUSTRIAL', title: 'Press Tool Mechanic', fixes: 'Mechanical/hydraulic press machines, press tools, dies, ejectors', industryContext: 'Sheet metal, Auto parts, Electrical', certification: '', tag: 'press_machine_repair', baseRateInr: 850, nearbyCount: 33),
  AtoZSpecialty(id: 'IND-predictive_maintenance', letter: 'P', sector: 'INDUSTRIAL', title: 'Predictive Maintenance Technician', fixes: 'Uses vibration analysis, thermography, oil analysis to predict failures', industryContext: 'Large factories, Power plants', certification: 'Vibration analysis (ISO 18436)', tag: 'predictive_maintenance', baseRateInr: 850, nearbyCount: 37),
  AtoZSpecialty(id: 'IND-calibration_quality', letter: 'Q', sector: 'INDUSTRIAL', title: 'Quality Control Technician (Maintenance side)', fixes: 'Inspect repaired machines for quality, calibrate measuring instruments', industryContext: 'All precision manufacturing', certification: '', tag: 'calibration_quality', baseRateInr: 850, nearbyCount: 35),
  AtoZSpecialty(id: 'IND-industrial_refrigeration', letter: 'R', sector: 'INDUSTRIAL', title: 'Refrigeration Mechanic (Industrial)', fixes: 'Industrial cold storage, blast freezers, process cooling systems, chillers', industryContext: 'Food processing, Chemical, Pharma', certification: '', tag: 'industrial_refrigeration', baseRateInr: 850, nearbyCount: 43),
  AtoZSpecialty(id: 'IND-robot_repair', letter: 'R', sector: 'INDUSTRIAL', title: 'Robotic Technician', fixes: 'Industrial robots (KUKA, ABB, Fanuc), robotic welding cells, pick & place', industryContext: 'Automotive (highest robot density)', certification: '', tag: 'robot_repair', baseRateInr: 1450, nearbyCount: 30),
  AtoZSpecialty(id: 'IND-rubber_moulding_repair', letter: 'R', sector: 'INDUSTRIAL', title: 'Rubber Moulding Technician', fixes: 'Rubber compression presses, injection moulding, autoclave', industryContext: 'Auto seals, Rubber goods, Tyres', certification: '', tag: 'rubber_moulding_repair', baseRateInr: 850, nearbyCount: 16),
  AtoZSpecialty(id: 'IND-servo_motor_repair', letter: 'S', sector: 'INDUSTRIAL', title: 'Servo Motor Technician', fixes: 'AC/DC servo motors, servo drives, encoder replacement, servo tuning', industryContext: 'CNC machines, Robotics, Printing', certification: '', tag: 'servo_motor_repair', baseRateInr: 850, nearbyCount: 42),
  AtoZSpecialty(id: 'IND-sheet_metal_repair', letter: 'S', sector: 'INDUSTRIAL', title: 'Sheet Metal Mechanic', fixes: 'Sheet metal working machines — shearing, bending, rolling, punching', industryContext: 'Auto body, Fabrication, HVAC ducting', certification: '', tag: 'sheet_metal_repair', baseRateInr: 850, nearbyCount: 36),
  AtoZSpecialty(id: 'IND-spindle_repair', letter: 'S', sector: 'INDUSTRIAL', title: 'Spindle Repair Technician', fixes: 'CNC spindles, grinding spindles, precision bearings, taper grinding', industryContext: 'CNC shops, Tool rooms', certification: '', tag: 'spindle_repair', baseRateInr: 1450, nearbyCount: 51),
  AtoZSpecialty(id: 'IND-steam_system_repair', letter: 'S', sector: 'INDUSTRIAL', title: 'Steam Fitter', fixes: 'Steam lines, steam traps, pressure reducing valves, steam headers', industryContext: 'Textile, Paper, Food processing', certification: '', tag: 'steam_system_repair', baseRateInr: 850, nearbyCount: 50),
  AtoZSpecialty(id: 'IND-switchgear_repair', letter: 'S', sector: 'INDUSTRIAL', title: 'Switch Gear Technician', fixes: 'HT/LT switchgear, circuit breakers, isolators, busbars, relays', industryContext: 'Large factories, Power distribution', certification: '', tag: 'switchgear_repair', baseRateInr: 1450, nearbyCount: 42),
  AtoZSpecialty(id: 'IND-turning_machining', letter: 'T', sector: 'INDUSTRIAL', title: 'Turner (Lathe Operator)', fixes: 'Lathe turning operations, shaft repair, custom parts making', industryContext: 'General engineering, Repair shops', certification: '', tag: 'turning_machining', baseRateInr: 850, nearbyCount: 45),
  AtoZSpecialty(id: 'IND-transformer_repair', letter: 'T', sector: 'INDUSTRIAL', title: 'Transformer Mechanic', fixes: 'Distribution transformers (11kV/433V), oil filtration, winding repair', industryContext: 'Industrial substations, Power distribution', certification: '', tag: 'transformer_repair', baseRateInr: 850, nearbyCount: 36),
  AtoZSpecialty(id: 'IND-turbine_repair', letter: 'T', sector: 'INDUSTRIAL', title: 'Turbine Technician', fixes: 'Steam/gas turbines, turbine blades, governor, lube oil systems', industryContext: 'Power plants, Sugar mills, Paper mills', certification: '', tag: 'turbine_repair', baseRateInr: 1450, nearbyCount: 30),
  AtoZSpecialty(id: 'IND-ups_battery_repair', letter: 'U', sector: 'INDUSTRIAL', title: 'UPS / Battery Technician', fixes: 'Industrial UPS systems (1kVA–500kVA), battery banks, chargers, inverters', industryContext: 'IT, Telecom, Hospitals, Banks, Factories', certification: '', tag: 'ups_battery_repair', baseRateInr: 850, nearbyCount: 48),
  AtoZSpecialty(id: 'IND-vacuum_system_repair', letter: 'V', sector: 'INDUSTRIAL', title: 'Vacuum System Technician', fixes: 'Industrial vacuum pumps, systems, vacuum furnaces, vacuum conveyors', industryContext: 'Semiconductor, Food packaging, Chemical', certification: '', tag: 'vacuum_system_repair', baseRateInr: 850, nearbyCount: 48),
  AtoZSpecialty(id: 'IND-vfd_drive_repair', letter: 'V', sector: 'INDUSTRIAL', title: 'VFD Technician (Variable Frequency Drive)', fixes: 'AC drives (VFDs), soft starters, motor speed controllers', industryContext: 'ALL industries (VFDs everywhere now)', certification: '', tag: 'vfd_drive_repair', baseRateInr: 850, nearbyCount: 23),
  AtoZSpecialty(id: 'IND-vibration_analysis', letter: 'V', sector: 'INDUSTRIAL', title: 'Vibration Analyst', fixes: 'Identifies machine faults through vibration analysis before failure', industryContext: 'Large factories, Power plants', certification: 'ISO 18436-2 (Category I/II/III)', tag: 'vibration_analysis', baseRateInr: 1450, nearbyCount: 27),
  AtoZSpecialty(id: 'IND-welding_general', letter: 'W', sector: 'INDUSTRIAL', title: 'Welder (General)', fixes: 'All metal joining, crack repair, structural welding, pipe welding', industryContext: 'ALL manufacturing industries', certification: '', tag: 'welding_general', baseRateInr: 850, nearbyCount: 24),
  AtoZSpecialty(id: 'IND-water_treatment_repair', letter: 'W', sector: 'INDUSTRIAL', title: 'Water Treatment Technician', fixes: 'RO plants, ETP (Effluent Treatment), water softeners, DM plants', industryContext: 'Textile, Chemical, Food, Pharma', certification: '', tag: 'water_treatment_repair', baseRateInr: 850, nearbyCount: 16),
  AtoZSpecialty(id: 'IND-winding_technician', letter: 'W', sector: 'INDUSTRIAL', title: 'Winding Technician', fixes: 'Motor coils, transformer windings, solenoid coils, contactor coils', industryContext: 'All industries', certification: '', tag: 'winding_technician', baseRateInr: 850, nearbyCount: 30),
  AtoZSpecialty(id: 'IND-radiography_inspection', letter: 'X', sector: 'INDUSTRIAL', title: 'X-Ray Machine Technician (Industrial)', fixes: 'Weld quality using industrial X-ray/radiography systems', industryContext: 'Pressure vessels, Pipelines, Castings', certification: 'BARC radiation safety', tag: 'radiography_inspection', baseRateInr: 1450, nearbyCount: 49),
  AtoZSpecialty(id: 'IND-tpm_maintenance', letter: 'Y', sector: 'INDUSTRIAL', title: 'Yield Improvement Technician', fixes: 'Reduce machine downtime, improve OEE (Overall Equipment Effectiveness)', industryContext: 'Large automotive, FMCG factories', certification: '', tag: 'tpm_maintenance', baseRateInr: 850, nearbyCount: 22),
  AtoZSpecialty(id: 'IND-preventive_maintenance', letter: 'Z', sector: 'INDUSTRIAL', title: 'Zero Breakdown Maintenance Technician', fixes: 'Plan and execute PM schedules, prevent breakdowns before they happen', industryContext: 'All large industries', certification: '', tag: 'preventive_maintenance', baseRateInr: 850, nearbyCount: 49),
  AtoZSpecialty(id: 'AUTO-ac_mechanic_auto', letter: 'A', sector: 'AUTOMOBILE', title: 'AC Mechanic (Auto)', fixes: 'fixes car AC, compressor, condenser, gas charging (R134a/R1234yf), blower motor', industryContext: '2W / Car / EV / Fleet', certification: 'R32 HVAC Certified', tag: 'ac_mechanic_auto', baseRateInr: 650, nearbyCount: 12),
  AtoZSpecialty(id: 'AUTO-auto_electrician', letter: 'A', sector: 'AUTOMOBILE', title: 'Auto Electrician', fixes: 'fixes car wiring, battery, alternator, fuses, sensors, ECU wiring harness', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'auto_electrician', baseRateInr: 650, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-auto_body_repair_technician', letter: 'A', sector: 'AUTOMOBILE', title: 'Auto Body Repair Technician', fixes: 'fixes dents, panel beating, accident damage repair', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'auto_body_repair_technician', baseRateInr: 650, nearbyCount: 12),
  AtoZSpecialty(id: 'AUTO-alignment_balancing_technician', letter: 'A', sector: 'AUTOMOBILE', title: 'Alignment & Balancing Technician', fixes: 'wheel alignment (4-wheel), tyre balancing, tracking', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'alignment_balancing_technician', baseRateInr: 650, nearbyCount: 37),
  AtoZSpecialty(id: 'AUTO-auto_glass_technician', letter: 'A', sector: 'AUTOMOBILE', title: 'Auto Glass Technician', fixes: 'windshield replacement, power window repair, defogger repair', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'auto_glass_technician', baseRateInr: 650, nearbyCount: 27),
  AtoZSpecialty(id: 'AUTO-adas_technician', letter: 'A', sector: 'AUTOMOBILE', title: 'ADAS Technician', fixes: 'fixes Advanced Driver Assistance Systems (new role 2024+), cameras, radar sensors', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'adas_technician', baseRateInr: 1000, nearbyCount: 42),
  AtoZSpecialty(id: 'AUTO-auto_upholstery_technician', letter: 'A', sector: 'AUTOMOBILE', title: 'Auto Upholstery Technician', fixes: 'fixes car seats, dashboard, interior fabrics, carpets', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'auto_upholstery_technician', baseRateInr: 650, nearbyCount: 52),
  AtoZSpecialty(id: 'AUTO-battery_technician_auto', letter: 'B', sector: 'AUTOMOBILE', title: 'Battery Technician (Auto)', fixes: 'fixes car batteries, jump start, battery load testing, replacement', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'battery_technician_auto', baseRateInr: 650, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-body_shop_painter', letter: 'B', sector: 'AUTOMOBILE', title: 'Body Shop Painter', fixes: 'car painting, dent removal + painting, colour matching, clear coat', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'body_shop_painter', baseRateInr: 650, nearbyCount: 52),
  AtoZSpecialty(id: 'AUTO-brake_mechanic', letter: 'B', sector: 'AUTOMOBILE', title: 'Brake Mechanic', fixes: 'fixes disc brakes, drum brakes, brake pads, callipers, brake fluid', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'brake_mechanic', baseRateInr: 650, nearbyCount: 37),
  AtoZSpecialty(id: 'AUTO-bike_mechanic_2_wheeler', letter: 'B', sector: 'AUTOMOBILE', title: 'Bike Mechanic (2-Wheeler)', fixes: 'fixes motorcycles, scooters, engine, gear box, chain drive', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'bike_mechanic_2_wheeler', baseRateInr: 650, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-bearing_replacement_technician', letter: 'B', sector: 'AUTOMOBILE', title: 'Bearing Replacement Technician', fixes: 'wheel bearings, hub bearings on cars and trucks', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'bearing_replacement_technician', baseRateInr: 650, nearbyCount: 27),
  AtoZSpecialty(id: 'AUTO-car_mechanic_general', letter: 'C', sector: 'AUTOMOBILE', title: 'Car Mechanic (General)', fixes: 'overall car repair — engine, gearbox, suspension, brakes', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'car_mechanic_general', baseRateInr: 650, nearbyCount: 32),
  AtoZSpecialty(id: 'AUTO-cng_lpg_kit_technician', letter: 'C', sector: 'AUTOMOBILE', title: 'CNG/LPG Kit Technician', fixes: 'installs/repairs CNG kits, LPG conversion, gas valves, regulators', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'cng_lpg_kit_technician', baseRateInr: 650, nearbyCount: 32),
  AtoZSpecialty(id: 'AUTO-clutch_specialist', letter: 'C', sector: 'AUTOMOBILE', title: 'Clutch Specialist', fixes: 'clutch plate, pressure plate, release bearing, flywheel replacement', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'clutch_specialist', baseRateInr: 650, nearbyCount: 52),
  AtoZSpecialty(id: 'AUTO-coolant_system_technician', letter: 'C', sector: 'AUTOMOBILE', title: 'Coolant System Technician', fixes: 'radiator repair, coolant flush, thermostat, water pump', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'coolant_system_technician', baseRateInr: 650, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-carburettor_mechanic', letter: 'C', sector: 'AUTOMOBILE', title: 'Carburettor Mechanic', fixes: 'old vehicles, carburettor cleaning, needle valve, jet cleaning', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'carburettor_mechanic', baseRateInr: 650, nearbyCount: 22),
  AtoZSpecialty(id: 'AUTO-commercial_vehicle_mechanic', letter: 'C', sector: 'AUTOMOBILE', title: 'Commercial Vehicle Mechanic', fixes: 'trucks, buses, tempo travellers, heavy vehicle repair', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'commercial_vehicle_mechanic', baseRateInr: 650, nearbyCount: 12),
  AtoZSpecialty(id: 'AUTO-crane_mounted_vehicle_mechanic', letter: 'C', sector: 'AUTOMOBILE', title: 'Crane Mounted Vehicle Mechanic', fixes: 'boom trucks, crane vehicles, hydraulic boom systems', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'crane_mounted_vehicle_mechanic', baseRateInr: 650, nearbyCount: 27),
  AtoZSpecialty(id: 'AUTO-diesel_mechanic_vehicles', letter: 'D', sector: 'AUTOMOBILE', title: 'Diesel Mechanic (Vehicles)', fixes: 'diesel cars, trucks, buses, fuel injection, diesel pumps', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'diesel_mechanic_vehicles', baseRateInr: 650, nearbyCount: 52),
  AtoZSpecialty(id: 'AUTO-differential_mechanic', letter: 'D', sector: 'AUTOMOBILE', title: 'Differential Mechanic', fixes: 'rear differential, front differential, diff oil change, pinion gear', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'differential_mechanic', baseRateInr: 650, nearbyCount: 27),
  AtoZSpecialty(id: 'AUTO-diagnostics_technician', letter: 'D', sector: 'AUTOMOBILE', title: 'Diagnostics Technician', fixes: 'OBD scanner, fault code reading, ECU diagnostics, DPF issues', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'diagnostics_technician', baseRateInr: 1000, nearbyCount: 32),
  AtoZSpecialty(id: 'AUTO-denting_painting_technician', letter: 'D', sector: 'AUTOMOBILE', title: 'Denting & Painting Technician', fixes: 'panel beating, putty work, primer, painting, finishing', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'denting_painting_technician', baseRateInr: 650, nearbyCount: 22),
  AtoZSpecialty(id: 'AUTO-engine_overhaul_mechanic', letter: 'E', sector: 'AUTOMOBILE', title: 'Engine Overhaul Mechanic', fixes: 'full engine rebuild, pistons, rings, valves, crankshaft', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'engine_overhaul_mechanic', baseRateInr: 650, nearbyCount: 42),
  AtoZSpecialty(id: 'AUTO-engine_tuning_technician', letter: 'E', sector: 'AUTOMOBILE', title: 'Engine Tuning Technician', fixes: 'ECU tuning, performance upgrades, fuel map adjustments', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'engine_tuning_technician', baseRateInr: 650, nearbyCount: 42),
  AtoZSpecialty(id: 'AUTO-exhaust_system_technician', letter: 'E', sector: 'AUTOMOBILE', title: 'Exhaust System Technician', fixes: 'exhaust pipe, catalytic converter, DPF, silencer repair', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'exhaust_system_technician', baseRateInr: 650, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-ev_technician', letter: 'E', sector: 'AUTOMOBILE', title: 'EV Technician', fixes: 'electric vehicle battery, motor, inverter, BMS, charging system repair', industryContext: '2W / Car / EV / Fleet', certification: 'HV EV Certified', tag: 'ev_technician', baseRateInr: 1000, nearbyCount: 32),
  AtoZSpecialty(id: 'AUTO-ev_battery_specialist', letter: 'E', sector: 'AUTOMOBILE', title: 'EV Battery Specialist', fixes: 'high-voltage battery pack, cell replacement, BMS diagnostics', industryContext: '2W / Car / EV / Fleet', certification: 'HV EV Certified', tag: 'ev_battery_specialist', baseRateInr: 1000, nearbyCount: 27),
  AtoZSpecialty(id: 'AUTO-ev_charging_technician', letter: 'E', sector: 'AUTOMOBILE', title: 'EV Charging Technician', fixes: 'EV charging stations, AC/DC chargers, EVSE installation', industryContext: '2W / Car / EV / Fleet', certification: 'HV EV Certified', tag: 'ev_charging_technician', baseRateInr: 1000, nearbyCount: 32),
  AtoZSpecialty(id: 'AUTO-electronic_fuel_injection_efi_technician', letter: 'E', sector: 'AUTOMOBILE', title: 'Electronic Fuel Injection (EFI) Technician', fixes: 'fuel injectors, fuel rail, MAP sensor, ECU', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'electronic_fuel_injection_efi_technician', baseRateInr: 650, nearbyCount: 42),
  AtoZSpecialty(id: 'AUTO-fuel_injection_specialist', letter: 'F', sector: 'AUTOMOBILE', title: 'Fuel Injection Specialist', fixes: 'common rail diesel, petrol direct injection, injector cleaning', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'fuel_injection_specialist', baseRateInr: 650, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-fuel_system_mechanic', letter: 'F', sector: 'AUTOMOBILE', title: 'Fuel System Mechanic', fixes: 'fuel pump, fuel filter, fuel tank, fuel lines repair', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'fuel_system_mechanic', baseRateInr: 650, nearbyCount: 22),
  AtoZSpecialty(id: 'AUTO-fleet_maintenance_technician', letter: 'F', sector: 'AUTOMOBILE', title: 'Fleet Maintenance Technician', fixes: 'maintains company fleets (cars, vans, trucks) — scheduled service', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'fleet_maintenance_technician', baseRateInr: 650, nearbyCount: 17),
  AtoZSpecialty(id: 'AUTO-four_wheeler_mechanic', letter: 'F', sector: 'AUTOMOBILE', title: 'Four Wheeler Mechanic', fixes: 'cars, SUVs, MUVs, jeeps — all mechanical repair', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'four_wheeler_mechanic', baseRateInr: 650, nearbyCount: 27),
  AtoZSpecialty(id: 'AUTO-gearbox_mechanic', letter: 'G', sector: 'AUTOMOBILE', title: 'Gearbox Mechanic', fixes: 'manual gearbox repair, synchromesh, gear shift issues', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'gearbox_mechanic', baseRateInr: 650, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-general_service_technician', letter: 'G', sector: 'AUTOMOBILE', title: 'General Service Technician', fixes: 'routine service — oil change, filters, spark plugs, fluids', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'general_service_technician', baseRateInr: 650, nearbyCount: 52),
  AtoZSpecialty(id: 'AUTO-heavy_vehicle_mechanic', letter: 'H', sector: 'AUTOMOBILE', title: 'Heavy Vehicle Mechanic', fixes: 'trucks (6/10/12/16 wheeler), buses, mining vehicles', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'heavy_vehicle_mechanic', baseRateInr: 1000, nearbyCount: 32),
  AtoZSpecialty(id: 'AUTO-hybrid_vehicle_technician', letter: 'H', sector: 'AUTOMOBILE', title: 'Hybrid Vehicle Technician', fixes: 'hybrid battery, dual powertrain, regenerative braking', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'hybrid_vehicle_technician', baseRateInr: 1000, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-hydraulic_system_mechanic', letter: 'H', sector: 'AUTOMOBILE', title: 'Hydraulic System Mechanic', fixes: 'truck hydraulic lifts, tipper hydraulics, power steering', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'hydraulic_system_mechanic', baseRateInr: 650, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-horn_electrical_accessories_mechanic', letter: 'H', sector: 'AUTOMOBILE', title: 'Horn & Electrical Accessories Mechanic', fixes: 'horns, music systems, lights, accessories fitting', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'horn_electrical_accessories_mechanic', baseRateInr: 650, nearbyCount: 22),
  AtoZSpecialty(id: 'AUTO-infotainment_technician', letter: 'I', sector: 'AUTOMOBILE', title: 'Infotainment Technician', fixes: 'car audio, touchscreen, GPS navigation, Bluetooth systems', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'infotainment_technician', baseRateInr: 650, nearbyCount: 37),
  AtoZSpecialty(id: 'AUTO-injector_cleaning_technician', letter: 'I', sector: 'AUTOMOBILE', title: 'Injector Cleaning Technician', fixes: 'ultrasonic fuel injector cleaning, flow testing', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'injector_cleaning_technician', baseRateInr: 650, nearbyCount: 17),
  AtoZSpecialty(id: 'AUTO-jeep_4x4_specialist', letter: 'J', sector: 'AUTOMOBILE', title: 'Jeep / 4x4 Specialist', fixes: 'off-road vehicles, 4WD transfer case, differential locks, lift kits', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'jeep_4x4_specialist', baseRateInr: 650, nearbyCount: 27),
  AtoZSpecialty(id: 'AUTO-knuckle_steering_repair_technician', letter: 'K', sector: 'AUTOMOBILE', title: 'Knuckle & Steering Repair Technician', fixes: 'steering knuckle, steering rack, tie rod, ball joint', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'knuckle_steering_repair_technician', baseRateInr: 650, nearbyCount: 12),
  AtoZSpecialty(id: 'AUTO-lcv_mechanic_light_commercial_vehicle', letter: 'L', sector: 'AUTOMOBILE', title: 'LCV Mechanic (Light Commercial Vehicle)', fixes: 'Tata Ace, Ashok Leyland DOST, Eicher trucks', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'lcv_mechanic_light_commercial_vehicle', baseRateInr: 650, nearbyCount: 27),
  AtoZSpecialty(id: 'AUTO-leaf_spring_suspension_mechanic', letter: 'L', sector: 'AUTOMOBILE', title: 'Leaf Spring / Suspension Mechanic', fixes: 'suspension springs, shock absorbers, struts, bushes', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'leaf_spring_suspension_mechanic', baseRateInr: 650, nearbyCount: 42),
  AtoZSpecialty(id: 'AUTO-lighting_technician_auto', letter: 'L', sector: 'AUTOMOBILE', title: 'Lighting Technician (Auto)', fixes: 'headlights, LED upgrades, DRL, taillight, interior lights', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'lighting_technician_auto', baseRateInr: 650, nearbyCount: 52),
  AtoZSpecialty(id: 'AUTO-multi_brand_car_mechanic', letter: 'M', sector: 'AUTOMOBILE', title: 'Multi-Brand Car Mechanic', fixes: 'works on all brands (not brand-specific)', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'multi_brand_car_mechanic', baseRateInr: 650, nearbyCount: 42),
  AtoZSpecialty(id: 'AUTO-motor_cycle_mechanic', letter: 'M', sector: 'AUTOMOBILE', title: 'Motor Cycle Mechanic', fixes: 'bikes (Hero, Bajaj, Royal Enfield, Honda, TVS, Yamaha)', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'motor_cycle_mechanic', baseRateInr: 650, nearbyCount: 22),
  AtoZSpecialty(id: 'AUTO-maruti_tata_hyundai_authorised_technician', letter: 'M', sector: 'AUTOMOBILE', title: 'Maruti / Tata / Hyundai Authorised Technician', fixes: 'brand-specific trained mechanic', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'maruti_tata_hyundai_authorised_technician', baseRateInr: 650, nearbyCount: 12),
  AtoZSpecialty(id: 'AUTO-nvh_technician_noise_vibration_harshness', letter: 'N', sector: 'AUTOMOBILE', title: 'NVH Technician (Noise Vibration Harshness)', fixes: 'diagnoses and fixes rattles, vibrations, squeaks', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'nvh_technician_noise_vibration_harshness', baseRateInr: 650, nearbyCount: 42),
  AtoZSpecialty(id: 'AUTO-obd_diagnostics_specialist', letter: 'O', sector: 'AUTOMOBILE', title: 'OBD Diagnostics Specialist', fixes: 'reads fault codes, clears check engine light, ECU programming', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'obd_diagnostics_specialist', baseRateInr: 1000, nearbyCount: 52),
  AtoZSpecialty(id: 'AUTO-off_road_vehicle_mechanic', letter: 'O', sector: 'AUTOMOBILE', title: 'Off-Road Vehicle Mechanic', fixes: '4WD systems, rock crawlers, safari vehicles', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'off_road_vehicle_mechanic', baseRateInr: 650, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-panel_beater', letter: 'P', sector: 'AUTOMOBILE', title: 'Panel Beater', fixes: 'straightens bent body panels after accident, before painting', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'panel_beater', baseRateInr: 650, nearbyCount: 27),
  AtoZSpecialty(id: 'AUTO-power_window_central_lock_technician', letter: 'P', sector: 'AUTOMOBILE', title: 'Power Window / Central Lock Technician', fixes: 'power windows, central locking, sunroof, mirrors', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'power_window_central_lock_technician', baseRateInr: 1000, nearbyCount: 22),
  AtoZSpecialty(id: 'AUTO-power_steering_mechanic', letter: 'P', sector: 'AUTOMOBILE', title: 'Power Steering Mechanic', fixes: 'hydraulic power steering, EPS (electric power steering) repair', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'power_steering_mechanic', baseRateInr: 650, nearbyCount: 37),
  AtoZSpecialty(id: 'AUTO-pre_delivery_inspection_pdi_technician', letter: 'P', sector: 'AUTOMOBILE', title: 'Pre-Delivery Inspection (PDI) Technician', fixes: 'checks new vehicles before delivery to customer', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'pre_delivery_inspection_pdi_technician', baseRateInr: 650, nearbyCount: 32),
  AtoZSpecialty(id: 'AUTO-pre_purchase_inspection_technician', letter: 'P', sector: 'AUTOMOBILE', title: 'Pre-Purchase Inspection Technician', fixes: 'checks used cars for buyers (UPTIME unique feature)', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'pre_purchase_inspection_technician', baseRateInr: 650, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-petrol_engine_mechanic', letter: 'P', sector: 'AUTOMOBILE', title: 'Petrol Engine Mechanic', fixes: 'petrol engine repair, timing belt, valve clearance, spark plugs', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'petrol_engine_mechanic', baseRateInr: 650, nearbyCount: 32),
  AtoZSpecialty(id: 'AUTO-quality_control_inspector_auto', letter: 'Q', sector: 'AUTOMOBILE', title: 'Quality Control Inspector (Auto)', fixes: 'inspects repaired vehicles for quality before delivery', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'quality_control_inspector_auto', baseRateInr: 650, nearbyCount: 37),
  AtoZSpecialty(id: 'AUTO-radiator_mechanic', letter: 'R', sector: 'AUTOMOBILE', title: 'Radiator Mechanic', fixes: 'radiator repair, re-coring, flush, cap replacement', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'radiator_mechanic', baseRateInr: 650, nearbyCount: 52),
  AtoZSpecialty(id: 'AUTO-recovery_vehicle_mechanic', letter: 'R', sector: 'AUTOMOBILE', title: 'Recovery Vehicle Mechanic', fixes: 'tow trucks, cranes, breakdown vans — vehicle recovery equipment', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'recovery_vehicle_mechanic', baseRateInr: 650, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-royal_enfield_specialist', letter: 'R', sector: 'AUTOMOBILE', title: 'Royal Enfield Specialist', fixes: 'old bullet engines, carburettor, electrical system, classic bikes', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'royal_enfield_specialist', baseRateInr: 650, nearbyCount: 42),
  AtoZSpecialty(id: 'AUTO-roadside_assistance_technician', letter: 'R', sector: 'AUTOMOBILE', title: 'Roadside Assistance Technician', fixes: 'emergency repair on road — tyre change, jump start, tow', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'roadside_assistance_technician', baseRateInr: 650, nearbyCount: 27),
  AtoZSpecialty(id: 'AUTO-suspension_specialist', letter: 'S', sector: 'AUTOMOBILE', title: 'Suspension Specialist', fixes: 'coilover, shock absorber, ball joint, control arm, bushings', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'suspension_specialist', baseRateInr: 650, nearbyCount: 27),
  AtoZSpecialty(id: 'AUTO-spark_plug_ignition_technician', letter: 'S', sector: 'AUTOMOBILE', title: 'Spark Plug & Ignition Technician', fixes: 'spark plugs, ignition coil, distributor, HT leads', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'spark_plug_ignition_technician', baseRateInr: 650, nearbyCount: 37),
  AtoZSpecialty(id: 'AUTO-scooter_mechanic', letter: 'S', sector: 'AUTOMOBILE', title: 'Scooter Mechanic', fixes: 'automatic scooters (Honda Activa, TVS Jupiter, Suzuki Access)', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'scooter_mechanic', baseRateInr: 650, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-seat_belt_airbag_technician', letter: 'S', sector: 'AUTOMOBILE', title: 'Seat Belt & Airbag Technician', fixes: 'SRS airbag system, seat belt pretensioner, clock spring', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'seat_belt_airbag_technician', baseRateInr: 650, nearbyCount: 22),
  AtoZSpecialty(id: 'AUTO-sunroof_panoramic_roof_technician', letter: 'S', sector: 'AUTOMOBILE', title: 'Sunroof / Panoramic Roof Technician', fixes: 'sunroof mechanism, seal replacement, drain clearing', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'sunroof_panoramic_roof_technician', baseRateInr: 650, nearbyCount: 52),
  AtoZSpecialty(id: 'AUTO-tyre_technician', letter: 'T', sector: 'AUTOMOBILE', title: 'Tyre Technician', fixes: 'tyre fitting, balancing, rotation, alignment, tubeless puncture repair', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'tyre_technician', baseRateInr: 650, nearbyCount: 42),
  AtoZSpecialty(id: 'AUTO-tractor_mechanic', letter: 'T', sector: 'AUTOMOBILE', title: 'Tractor Mechanic', fixes: 'farm tractors (Mahindra, John Deere, Sonalika) — engine, PTO, hydraulic', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'tractor_mechanic', baseRateInr: 1000, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-truck_mechanic', letter: 'T', sector: 'AUTOMOBILE', title: 'Truck Mechanic', fixes: 'heavy trucks — engine overhaul, gearbox, axle, braking systems', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'truck_mechanic', baseRateInr: 1000, nearbyCount: 37),
  AtoZSpecialty(id: 'AUTO-transmission_specialist', letter: 'T', sector: 'AUTOMOBILE', title: 'Transmission Specialist', fixes: 'automatic gearbox, CVT, DSG, AMT, torque converter repair', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'transmission_specialist', baseRateInr: 1000, nearbyCount: 37),
  AtoZSpecialty(id: 'AUTO-timing_belt_chain_specialist', letter: 'T', sector: 'AUTOMOBILE', title: 'Timing Belt / Chain Specialist', fixes: 'timing belt change, timing chain tensioner, VVT system', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'timing_belt_chain_specialist', baseRateInr: 650, nearbyCount: 27),
  AtoZSpecialty(id: 'AUTO-two_wheeler_mechanic', letter: 'T', sector: 'AUTOMOBILE', title: 'Two Wheeler Mechanic', fixes: 'bikes and scooters, carburettor, FI, gear box, clutch, battery', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'two_wheeler_mechanic', baseRateInr: 650, nearbyCount: 22),
  AtoZSpecialty(id: 'AUTO-underbody_coating_technician', letter: 'U', sector: 'AUTOMOBILE', title: 'Underbody Coating Technician', fixes: 'anti-rust coating, underbody protection, rustproofing', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'underbody_coating_technician', baseRateInr: 650, nearbyCount: 17),
  AtoZSpecialty(id: 'AUTO-used_car_reconditioning_technician', letter: 'U', sector: 'AUTOMOBILE', title: 'Used Car Reconditioning Technician', fixes: 'prepares used cars for resale — full refurbishment', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'used_car_reconditioning_technician', baseRateInr: 650, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-vehicle_diagnostics_technician', letter: 'V', sector: 'AUTOMOBILE', title: 'Vehicle Diagnostics Technician', fixes: 'advanced ECU diagnostics, live data analysis, actuator testing', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'vehicle_diagnostics_technician', baseRateInr: 1000, nearbyCount: 27),
  AtoZSpecialty(id: 'AUTO-vehicle_inspection_technician', letter: 'V', sector: 'AUTOMOBILE', title: 'Vehicle Inspection Technician', fixes: 'fitness certificates, safety checks, RTO inspection prep', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'vehicle_inspection_technician', baseRateInr: 650, nearbyCount: 22),
  AtoZSpecialty(id: 'AUTO-vintage_classic_car_mechanic', letter: 'V', sector: 'AUTOMOBILE', title: 'Vintage / Classic Car Mechanic', fixes: 'restoration of old vehicles, period-correct repairs', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'vintage_classic_car_mechanic', baseRateInr: 650, nearbyCount: 27),
  AtoZSpecialty(id: 'AUTO-wheel_hub_bearing_mechanic', letter: 'W', sector: 'AUTOMOBILE', title: 'Wheel Hub & Bearing Mechanic', fixes: 'wheel hub assembly, hub bearing, ABS sensor replacement', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'wheel_hub_bearing_mechanic', baseRateInr: 650, nearbyCount: 17),
  AtoZSpecialty(id: 'AUTO-windshield_glass_technician', letter: 'W', sector: 'AUTOMOBILE', title: 'Windshield & Glass Technician', fixes: 'windshield replacement, ADAS camera recalibration after glass', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'windshield_glass_technician', baseRateInr: 650, nearbyCount: 22),
  AtoZSpecialty(id: 'AUTO-wiring_harness_technician', letter: 'W', sector: 'AUTOMOBILE', title: 'Wiring Harness Technician', fixes: 'full vehicle wiring, short circuit finding, harness replacement', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'wiring_harness_technician', baseRateInr: 650, nearbyCount: 47),
  AtoZSpecialty(id: 'AUTO-xenon_hid_led_headlight_technician', letter: 'X', sector: 'AUTOMOBILE', title: 'Xenon / HID / LED Headlight Technician', fixes: 'projector headlight upgrade, HID ballast, LED conversion', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'xenon_hid_led_headlight_technician', baseRateInr: 650, nearbyCount: 22),
  AtoZSpecialty(id: 'AUTO-yard_fleet_inspector', letter: 'Y', sector: 'AUTOMOBILE', title: 'Yard / Fleet Inspector', fixes: 'inspects entire fleet daily, notes issues, schedules service', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'yard_fleet_inspector', baseRateInr: 650, nearbyCount: 32),
  AtoZSpecialty(id: 'AUTO-zero_emission_vehicle_zev_specialist', letter: 'Z', sector: 'AUTOMOBILE', title: 'Zero-Emission Vehicle (ZEV) Specialist', fixes: 'electric + hydrogen vehicles, future mobility tech', industryContext: '2W / Car / EV / Fleet', certification: 'UPTIME Verified', tag: 'zero_emission_vehicle_zev_specialist', baseRateInr: 650, nearbyCount: 22),
  AtoZSpecialty(id: 'ELEC-ac_technician_split_window', letter: 'A', sector: 'ELECTRONICS', title: 'AC Technician (Split/Window)', fixes: 'fixes split AC, window AC, inverter AC — gas charging, compressor, PCB', industryContext: 'Home / Office / Smart Devices', certification: 'R32 HVAC Certified', tag: 'ac_technician_split_window', baseRateInr: 499, nearbyCount: 17),
  AtoZSpecialty(id: 'ELEC-ac_technician_central_cassette', letter: 'A', sector: 'ELECTRONICS', title: 'AC Technician (Central/Cassette)', fixes: 'fixes central AC, cassette AC, ducted systems in offices', industryContext: 'Home / Office / Smart Devices', certification: 'R32 HVAC Certified', tag: 'ac_technician_central_cassette', baseRateInr: 849, nearbyCount: 37),
  AtoZSpecialty(id: 'ELEC-air_cooler_technician', letter: 'A', sector: 'ELECTRONICS', title: 'Air Cooler Technician', fixes: 'fixes desert coolers, tower coolers, motor, pump, cooling pads', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'air_cooler_technician', baseRateInr: 499, nearbyCount: 27),
  AtoZSpecialty(id: 'ELEC-audio_system_technician', letter: 'A', sector: 'ELECTRONICS', title: 'Audio System Technician', fixes: 'fixes home theatres, amplifiers, speakers, soundbars', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'audio_system_technician', baseRateInr: 499, nearbyCount: 37),
  AtoZSpecialty(id: 'ELEC-antenna_technician', letter: 'A', sector: 'ELECTRONICS', title: 'Antenna Technician', fixes: 'TV antenna, DTH dish alignment, set-top box repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'antenna_technician', baseRateInr: 499, nearbyCount: 12),
  AtoZSpecialty(id: 'ELEC-battery_replacement_technician', letter: 'B', sector: 'ELECTRONICS', title: 'Battery Replacement Technician', fixes: 'mobile phones, laptops, power banks, UPS batteries', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'battery_replacement_technician', baseRateInr: 499, nearbyCount: 27),
  AtoZSpecialty(id: 'ELEC-biometric_device_technician', letter: 'B', sector: 'ELECTRONICS', title: 'Biometric Device Technician', fixes: 'fixes fingerprint scanners, attendance machines', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'biometric_device_technician', baseRateInr: 499, nearbyCount: 12),
  AtoZSpecialty(id: 'ELEC-bluetooth_device_repair', letter: 'B', sector: 'ELECTRONICS', title: 'Bluetooth Device Repair', fixes: 'wireless earphones, headphones, speakers, circuit repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'bluetooth_device_repair', baseRateInr: 499, nearbyCount: 37),
  AtoZSpecialty(id: 'ELEC-cctv_security_camera_technician', letter: 'C', sector: 'ELECTRONICS', title: 'CCTV / Security Camera Technician', fixes: 'installs/fixes CCTV cameras, DVR/NVR, video recording', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'cctv_security_camera_technician', baseRateInr: 499, nearbyCount: 42),
  AtoZSpecialty(id: 'ELEC-computer_hardware_technician', letter: 'C', sector: 'ELECTRONICS', title: 'Computer Hardware Technician', fixes: 'desktop PC repair, motherboard, RAM, HDD, GPU, PSU', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'computer_hardware_technician', baseRateInr: 499, nearbyCount: 17),
  AtoZSpecialty(id: 'ELEC-coffee_machine_technician', letter: 'C', sector: 'ELECTRONICS', title: 'Coffee Machine Technician', fixes: 'fixes espresso machines, bean-to-cup, commercial coffee machines', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'coffee_machine_technician', baseRateInr: 499, nearbyCount: 47),
  AtoZSpecialty(id: 'ELEC-chimney_exhaust_hood_technician', letter: 'C', sector: 'ELECTRONICS', title: 'Chimney / Exhaust Hood Technician', fixes: 'kitchen chimney cleaning, motor, filter, suction repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'chimney_exhaust_hood_technician', baseRateInr: 499, nearbyCount: 42),
  AtoZSpecialty(id: 'ELEC-cooktop_hob_technician', letter: 'C', sector: 'ELECTRONICS', title: 'Cooktop / Hob Technician', fixes: 'gas hob, induction cooktop, glass top repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'cooktop_hob_technician', baseRateInr: 499, nearbyCount: 42),
  AtoZSpecialty(id: 'ELEC-dishwasher_technician', letter: 'D', sector: 'ELECTRONICS', title: 'Dishwasher Technician', fixes: 'fixes dishwashers, pump, spray arm, control board, door latch', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'dishwasher_technician', baseRateInr: 499, nearbyCount: 27),
  AtoZSpecialty(id: 'ELEC-dth_set_top_box_technician', letter: 'D', sector: 'ELECTRONICS', title: 'DTH / Set-Top Box Technician', fixes: 'Tata Sky, Airtel DTH, Dish TV box repair, smart card issues', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'dth_set_top_box_technician', baseRateInr: 499, nearbyCount: 17),
  AtoZSpecialty(id: 'ELEC-data_recovery_specialist', letter: 'D', sector: 'ELECTRONICS', title: 'Data Recovery Specialist', fixes: 'recovers data from crashed hard drives, SSDs, memory cards', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'data_recovery_specialist', baseRateInr: 849, nearbyCount: 42),
  AtoZSpecialty(id: 'ELEC-dslr_camera_repair_technician', letter: 'D', sector: 'ELECTRONICS', title: 'DSLR / Camera Repair Technician', fixes: 'fixes digital cameras, lens, shutter, sensor cleaning', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'dslr_camera_repair_technician', baseRateInr: 499, nearbyCount: 32),
  AtoZSpecialty(id: 'ELEC-electric_water_heater_technician', letter: 'E', sector: 'ELECTRONICS', title: 'Electric Water Heater Technician', fixes: 'fixes geysers, water heaters, element, thermostat, safety valve', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'electric_water_heater_technician', baseRateInr: 499, nearbyCount: 37),
  AtoZSpecialty(id: 'ELEC-electric_iron_technician', letter: 'E', sector: 'ELECTRONICS', title: 'Electric Iron Technician', fixes: 'fixes steam irons, dry irons, element, thermostat, cord', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'electric_iron_technician', baseRateInr: 499, nearbyCount: 42),
  AtoZSpecialty(id: 'ELEC-electric_chimney_technician', letter: 'E', sector: 'ELECTRONICS', title: 'Electric Chimney Technician', fixes: 'kitchen chimney suction motor, filters, auto-clean systems', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'electric_chimney_technician', baseRateInr: 499, nearbyCount: 12),
  AtoZSpecialty(id: 'ELEC-electronic_pcb_repair_technician', letter: 'E', sector: 'ELECTRONICS', title: 'Electronic PCB Repair Technician', fixes: 'circuit board repair, SMD components, soldering, re-balling', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'electronic_pcb_repair_technician', baseRateInr: 849, nearbyCount: 37),
  AtoZSpecialty(id: 'ELEC-electronic_safe_locker_technician', letter: 'E', sector: 'ELECTRONICS', title: 'Electronic Safe / Locker Technician', fixes: 'digital locks, biometric safes, keypad repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'electronic_safe_locker_technician', baseRateInr: 499, nearbyCount: 52),
  AtoZSpecialty(id: 'ELEC-fan_repair_technician', letter: 'F', sector: 'ELECTRONICS', title: 'Fan Repair Technician', fixes: 'ceiling fans, table fans, exhaust fans, pedestal fans, motor, capacitor', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'fan_repair_technician', baseRateInr: 499, nearbyCount: 27),
  AtoZSpecialty(id: 'ELEC-food_processor_technician', letter: 'F', sector: 'ELECTRONICS', title: 'Food Processor Technician', fixes: 'mixers, grinders, food processors, motor, blade, jar', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'food_processor_technician', baseRateInr: 499, nearbyCount: 47),
  AtoZSpecialty(id: 'ELEC-flood_light_led_light_technician', letter: 'F', sector: 'ELECTRONICS', title: 'Flood Light / LED Light Technician', fixes: 'street lights, LED flood lights, driver repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'flood_light_led_light_technician', baseRateInr: 499, nearbyCount: 47),
  AtoZSpecialty(id: 'ELEC-gaming_console_technician', letter: 'G', sector: 'ELECTRONICS', title: 'Gaming Console Technician', fixes: 'PlayStation, Xbox, Nintendo repair — HDMI port, controller, disc drive', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'gaming_console_technician', baseRateInr: 499, nearbyCount: 47),
  AtoZSpecialty(id: 'ELEC-gas_stove_technician', letter: 'G', sector: 'ELECTRONICS', title: 'Gas Stove Technician', fixes: 'gas burners, ignition, regulator, pipeline connections', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'gas_stove_technician', baseRateInr: 499, nearbyCount: 22),
  AtoZSpecialty(id: 'ELEC-geyser_gas_technician', letter: 'G', sector: 'ELECTRONICS', title: 'Geyser (Gas) Technician', fixes: 'gas water heaters, ignition, burner, thermocouple repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'geyser_gas_technician', baseRateInr: 499, nearbyCount: 37),
  AtoZSpecialty(id: 'ELEC-home_automation_technician', letter: 'H', sector: 'ELECTRONICS', title: 'Home Automation Technician', fixes: 'smart home devices, Alexa, Google Home, smart switches, integration', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'home_automation_technician', baseRateInr: 499, nearbyCount: 52),
  AtoZSpecialty(id: 'ELEC-home_theatre_technician', letter: 'H', sector: 'ELECTRONICS', title: 'Home Theatre Technician', fixes: '5.1/7.1 surround systems, receiver, speaker, HDMI matrix', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'home_theatre_technician', baseRateInr: 499, nearbyCount: 37),
  AtoZSpecialty(id: 'ELEC-hdd_ssd_repair_technician', letter: 'H', sector: 'ELECTRONICS', title: 'HDD / SSD Repair Technician', fixes: 'hard disk repair, SSD fault diagnosis, data recovery', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'hdd_ssd_repair_technician', baseRateInr: 499, nearbyCount: 12),
  AtoZSpecialty(id: 'ELEC-induction_cooktop_technician', letter: 'I', sector: 'ELECTRONICS', title: 'Induction Cooktop Technician', fixes: 'fixes induction stoves, IGBT module, control board, coil', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'induction_cooktop_technician', baseRateInr: 499, nearbyCount: 17),
  AtoZSpecialty(id: 'ELEC-intercom_technician', letter: 'I', sector: 'ELECTRONICS', title: 'Intercom Technician', fixes: 'video door phone, intercom systems, apartment entry panels', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'intercom_technician', baseRateInr: 499, nearbyCount: 17),
  AtoZSpecialty(id: 'ELEC-internet_router_modem_technician', letter: 'I', sector: 'ELECTRONICS', title: 'Internet Router / Modem Technician', fixes: 'WiFi router repair, firmware update, antenna replacement', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'internet_router_modem_technician', baseRateInr: 499, nearbyCount: 47),
  AtoZSpecialty(id: 'ELEC-juicer_mixer_grinder_technician', letter: 'J', sector: 'ELECTRONICS', title: 'Juicer / Mixer / Grinder Technician', fixes: 'kitchen appliances, motor winding, brush, carbon', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'juicer_mixer_grinder_technician', baseRateInr: 499, nearbyCount: 52),
  AtoZSpecialty(id: 'ELEC-keyboard_laptop_input_technician', letter: 'K', sector: 'ELECTRONICS', title: 'Keyboard / Laptop Input Technician', fixes: 'keyboard replacement, trackpad repair, USB ports', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'keyboard_laptop_input_technician', baseRateInr: 499, nearbyCount: 47),
  AtoZSpecialty(id: 'ELEC-laptop_technician', letter: 'L', sector: 'ELECTRONICS', title: 'Laptop Technician', fixes: 'motherboard repair, screen replacement, keyboard, hinges, charging port', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'laptop_technician', baseRateInr: 499, nearbyCount: 52),
  AtoZSpecialty(id: 'ELEC-led_lcd_tv_technician', letter: 'L', sector: 'ELECTRONICS', title: 'LED / LCD TV Technician', fixes: 'LED TV, LCD TV, OLED TV repair — panel, backlight, T-con board', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'led_lcd_tv_technician', baseRateInr: 499, nearbyCount: 37),
  AtoZSpecialty(id: 'ELEC-landline_epabx_technician', letter: 'L', sector: 'ELECTRONICS', title: 'Landline / EPABX Technician', fixes: 'office phone systems, EPABX boards, VoIP phones', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'landline_epabx_technician', baseRateInr: 499, nearbyCount: 12),
  AtoZSpecialty(id: 'ELEC-mobile_phone_technician', letter: 'M', sector: 'ELECTRONICS', title: 'Mobile Phone Technician', fixes: 'all smartphone repair — screen, battery, charging port, camera, motherboard', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'mobile_phone_technician', baseRateInr: 499, nearbyCount: 37),
  AtoZSpecialty(id: 'ELEC-microwave_oven_technician', letter: 'M', sector: 'ELECTRONICS', title: 'Microwave Oven Technician', fixes: 'fixes all microwave ovens — magnetron, door latch, turntable, PCB', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'microwave_oven_technician', baseRateInr: 499, nearbyCount: 47),
  AtoZSpecialty(id: 'ELEC-monitor_technician', letter: 'M', sector: 'ELECTRONICS', title: 'Monitor Technician', fixes: 'computer monitors, LED monitors, power board, display panel repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'monitor_technician', baseRateInr: 499, nearbyCount: 12),
  AtoZSpecialty(id: 'ELEC-music_system_technician', letter: 'M', sector: 'ELECTRONICS', title: 'Music System Technician', fixes: 'hi-fi systems, receivers, turntables, tape decks repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'music_system_technician', baseRateInr: 499, nearbyCount: 37),
  AtoZSpecialty(id: 'ELEC-network_equipment_technician', letter: 'N', sector: 'ELECTRONICS', title: 'Network Equipment Technician', fixes: 'switches, routers, patch panels, server room equipment', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'network_equipment_technician', baseRateInr: 499, nearbyCount: 17),
  AtoZSpecialty(id: 'ELEC-otg_mini_oven_technician', letter: 'O', sector: 'ELECTRONICS', title: 'OTG / Mini Oven Technician', fixes: 'fixes OTG ovens, electric ovens, heating element, thermostat', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'otg_mini_oven_technician', baseRateInr: 499, nearbyCount: 52),
  AtoZSpecialty(id: 'ELEC-office_equipment_technician', letter: 'O', sector: 'ELECTRONICS', title: 'Office Equipment Technician', fixes: 'photocopiers, printers, scanners, fax machines repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'office_equipment_technician', baseRateInr: 499, nearbyCount: 12),
  AtoZSpecialty(id: 'ELEC-printer_technician', letter: 'P', sector: 'ELECTRONICS', title: 'Printer Technician', fixes: 'inkjet, laser, thermal printers — head cleaning, drum, toner, cartridge', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'printer_technician', baseRateInr: 499, nearbyCount: 12),
  AtoZSpecialty(id: 'ELEC-projector_technician', letter: 'P', sector: 'ELECTRONICS', title: 'Projector Technician', fixes: 'fixes LCD/DLP projectors — lamp, lens, cooling fan, input board', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'projector_technician', baseRateInr: 499, nearbyCount: 22),
  AtoZSpecialty(id: 'ELEC-power_bank_repair_technician', letter: 'P', sector: 'ELECTRONICS', title: 'Power Bank Repair Technician', fixes: 'fixes power banks, cell replacement, charging circuit', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'power_bank_repair_technician', baseRateInr: 499, nearbyCount: 17),
  AtoZSpecialty(id: 'ELEC-pos_machine_technician', letter: 'P', sector: 'ELECTRONICS', title: 'POS Machine Technician', fixes: 'billing machines, barcode scanners, receipt printers', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'pos_machine_technician', baseRateInr: 499, nearbyCount: 32),
  AtoZSpecialty(id: 'ELEC-plasma_tv_technician', letter: 'P', sector: 'ELECTRONICS', title: 'Plasma TV Technician', fixes: 'older plasma TVs, sustain board, address board, power supply', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'plasma_tv_technician', baseRateInr: 499, nearbyCount: 22),
  AtoZSpecialty(id: 'ELEC-quality_tester_electronics', letter: 'Q', sector: 'ELECTRONICS', title: 'Quality Tester (Electronics)', fixes: 'tests repaired devices before return to customer', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'quality_tester_electronics', baseRateInr: 499, nearbyCount: 17),
  AtoZSpecialty(id: 'ELEC-refrigerator_technician', letter: 'R', sector: 'ELECTRONICS', title: 'Refrigerator Technician', fixes: 'all fridge types — compressor, thermostat, gas refilling, door seal, PCB', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'refrigerator_technician', baseRateInr: 499, nearbyCount: 37),
  AtoZSpecialty(id: 'ELEC-room_heater_technician', letter: 'R', sector: 'ELECTRONICS', title: 'Room Heater Technician', fixes: 'oil-filled radiators, room heaters, fan heaters, coil replacement', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'room_heater_technician', baseRateInr: 499, nearbyCount: 32),
  AtoZSpecialty(id: 'ELEC-router_wifi_technician', letter: 'R', sector: 'ELECTRONICS', title: 'Router / WiFi Technician', fixes: 'home/office WiFi setup, range extender, mesh network repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'router_wifi_technician', baseRateInr: 499, nearbyCount: 42),
  AtoZSpecialty(id: 'ELEC-smart_tv_technician', letter: 'S', sector: 'ELECTRONICS', title: 'Smart TV Technician', fixes: 'Android TV, Smart TV — HDMI board, WiFi module, OS update, panel repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'smart_tv_technician', baseRateInr: 499, nearbyCount: 17),
  AtoZSpecialty(id: 'ELEC-smartphone_screen_replacement_technician', letter: 'S', sector: 'ELECTRONICS', title: 'Smartphone Screen Replacement Technician', fixes: 'all brands — Samsung, iPhone, OnePlus, Vivo, Oppo', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'smartphone_screen_replacement_technician', baseRateInr: 499, nearbyCount: 32),
  AtoZSpecialty(id: 'ELEC-smart_watch_repair_technician', letter: 'S', sector: 'ELECTRONICS', title: 'Smart Watch Repair Technician', fixes: 'Apple Watch, Samsung Galaxy Watch, Fitbit repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'smart_watch_repair_technician', baseRateInr: 499, nearbyCount: 22),
  AtoZSpecialty(id: 'ELEC-solar_panel_technician', letter: 'S', sector: 'ELECTRONICS', title: 'Solar Panel Technician', fixes: 'rooftop solar, inverter, charge controller, panel cleaning repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'solar_panel_technician', baseRateInr: 849, nearbyCount: 32),
  AtoZSpecialty(id: 'ELEC-security_system_technician', letter: 'S', sector: 'ELECTRONICS', title: 'Security System Technician', fixes: 'alarm systems, motion sensors, video analytics, access control', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'security_system_technician', baseRateInr: 499, nearbyCount: 52),
  AtoZSpecialty(id: 'ELEC-stabilizer_voltage_regulator_technician', letter: 'S', sector: 'ELECTRONICS', title: 'Stabilizer / Voltage Regulator Technician', fixes: 'AC stabilizers, servo stabilizers, relay type repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'stabilizer_voltage_regulator_technician', baseRateInr: 499, nearbyCount: 37),
  AtoZSpecialty(id: 'ELEC-tv_technician_led_lcd_smart_oled', letter: 'T', sector: 'ELECTRONICS', title: 'TV Technician (LED/LCD/Smart/OLED)', fixes: 'all TV types — Samsung, LG, Sony, Mi, OnePlus repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'tv_technician_led_lcd_smart_oled', baseRateInr: 849, nearbyCount: 47),
  AtoZSpecialty(id: 'ELEC-tablet_repair_technician', letter: 'T', sector: 'ELECTRONICS', title: 'Tablet Repair Technician', fixes: 'iPad, Android tablet — screen, battery, charging port, camera', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'tablet_repair_technician', baseRateInr: 499, nearbyCount: 42),
  AtoZSpecialty(id: 'ELEC-telephone_exchange_epabx_technician', letter: 'T', sector: 'ELECTRONICS', title: 'Telephone Exchange (EPABX) Technician', fixes: 'office telephone systems, IP-PBX, VoIP', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'telephone_exchange_epabx_technician', baseRateInr: 499, nearbyCount: 17),
  AtoZSpecialty(id: 'ELEC-toaster_sandwich_maker_technician', letter: 'T', sector: 'ELECTRONICS', title: 'Toaster / Sandwich Maker Technician', fixes: 'kitchen appliances, heating element, thermostat', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'toaster_sandwich_maker_technician', baseRateInr: 499, nearbyCount: 52),
  AtoZSpecialty(id: 'ELEC-ups_technician_home_office', letter: 'U', sector: 'ELECTRONICS', title: 'UPS Technician (Home/Office)', fixes: 'home UPS, office UPS, inverter repair, battery replacement', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'ups_technician_home_office', baseRateInr: 499, nearbyCount: 17),
  AtoZSpecialty(id: 'ELEC-ultrasonic_cleaner_technician', letter: 'U', sector: 'ELECTRONICS', title: 'Ultrasonic Cleaner Technician', fixes: 'fixes ultrasonic cleaning machines used in repair shops', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'ultrasonic_cleaner_technician', baseRateInr: 499, nearbyCount: 22),
  AtoZSpecialty(id: 'ELEC-vsat_satellite_equipment_technician', letter: 'V', sector: 'ELECTRONICS', title: 'VSAT / Satellite Equipment Technician', fixes: 'satellite dish, modems, set-top box for remote areas', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'vsat_satellite_equipment_technician', baseRateInr: 499, nearbyCount: 17),
  AtoZSpecialty(id: 'ELEC-vacuum_cleaner_technician', letter: 'V', sector: 'ELECTRONICS', title: 'Vacuum Cleaner Technician', fixes: 'wet/dry vacuum cleaners, motor, filter, suction pipe repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'vacuum_cleaner_technician', baseRateInr: 499, nearbyCount: 47),
  AtoZSpecialty(id: 'ELEC-voip_ip_phone_technician', letter: 'V', sector: 'ELECTRONICS', title: 'VoIP / IP Phone Technician', fixes: 'office IP phones, SIP devices, conference phones', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'voip_ip_phone_technician', baseRateInr: 499, nearbyCount: 52),
  AtoZSpecialty(id: 'ELEC-washing_machine_technician', letter: 'W', sector: 'ELECTRONICS', title: 'Washing Machine Technician', fixes: 'semi-auto, fully-auto, front-load, top-load — drum, motor, PCB, pump', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'washing_machine_technician', baseRateInr: 499, nearbyCount: 52),
  AtoZSpecialty(id: 'ELEC-water_purifier_technician', letter: 'W', sector: 'ELECTRONICS', title: 'Water Purifier Technician', fixes: 'RO, UV, UF purifiers — membrane, filter, UV lamp, pump repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'water_purifier_technician', baseRateInr: 499, nearbyCount: 47),
  AtoZSpecialty(id: 'ELEC-water_dispenser_technician', letter: 'W', sector: 'ELECTRONICS', title: 'Water Dispenser Technician', fixes: 'hot/cold water dispensers, compressor, heating coil, tap', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'water_dispenser_technician', baseRateInr: 499, nearbyCount: 52),
  AtoZSpecialty(id: 'ELEC-weighing_scale_technician', letter: 'W', sector: 'ELECTRONICS', title: 'Weighing Scale Technician', fixes: 'electronic weighing scales, load cell, display board, calibration', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'weighing_scale_technician', baseRateInr: 499, nearbyCount: 47),
  AtoZSpecialty(id: 'ELEC-wireless_doorbell_technician', letter: 'W', sector: 'ELECTRONICS', title: 'Wireless Doorbell Technician', fixes: 'video doorbell, smart bell, battery, WiFi connectivity', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'wireless_doorbell_technician', baseRateInr: 499, nearbyCount: 17),
  AtoZSpecialty(id: 'ELEC-x_box_gaming_device_technician', letter: 'X', sector: 'ELECTRONICS', title: 'X-Box / Gaming Device Technician', fixes: 'gaming consoles, controllers, HDMI, disc drive repair', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'x_box_gaming_device_technician', baseRateInr: 499, nearbyCount: 37),
  AtoZSpecialty(id: 'ELEC-youtube_smart_tv_setup_technician', letter: 'Y', sector: 'ELECTRONICS', title: 'YouTube / Smart TV Setup Technician', fixes: 'Android TV setup, app installation, network config', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'youtube_smart_tv_setup_technician', baseRateInr: 499, nearbyCount: 52),
  AtoZSpecialty(id: 'ELEC-zero_waste_electronics_repair_specialist', letter: 'Z', sector: 'ELECTRONICS', title: 'Zero Waste Electronics Repair Specialist', fixes: 'focus on repairing instead of replacing, sustainability', industryContext: 'Home / Office / Smart Devices', certification: 'UPTIME Verified', tag: 'zero_waste_electronics_repair_specialist', baseRateInr: 499, nearbyCount: 32),
];

const List<CatalogTechnician> kCatalogTechnicians = [
  CatalogTechnician(id: 201, fullName: 'Rajesh Kumar Sharma', sector: 'INDUSTRIAL', tradeTitle: 'L3 Master CNC Spindle, Lathe & VMC Engineer', cluster: 'Peenya 4th Phase', verificationLevel: 3, rating: 4.9, jobsCompleted: 428, experienceYears: 11, distanceKm: 1.6, etaMinutes: 11, baseRateInr: 1200, badges: ['L3 Master', 'Fanuc & Siemens Certified', 'Polygon NFT #482'], keywords: ['cnc', 'spindle', 'lathe', 'milling', 'machinist', 'grinder', 'turner', 'die', 'tool', 'jig', 'fixture', 'servo', 'laser', 'calibration', 'quality', 'fitting', 'bearing']),
  CatalogTechnician(id: 202, fullName: 'Karthik N. Gowda', sector: 'INDUSTRIAL', tradeTitle: 'PLC, SCADA, VFD & Factory Automation Lead', cluster: 'Peenya 2nd Stage', verificationLevel: 3, rating: 4.9, jobsCompleted: 312, experienceYears: 9, distanceKm: 2.4, etaMinutes: 14, baseRateInr: 1350, badges: ['L3 Master', 'Siemens S7 / Allen Bradley', 'Polygon NFT #519'], keywords: ['plc', 'automation', 'vfd', 'drive', 'control', 'panel', 'robot', 'servo', 'instrumentation', 'emi', 'emc', 'scada', 'hmi', 'yield', 'tpm', 'preventive', 'predictive']),
  CatalogTechnician(id: 203, fullName: 'Manjunath R. Hegde', sector: 'INDUSTRIAL', tradeTitle: 'IBR Certified Steam Boiler, Furnace & Thermal Engineer', cluster: 'Bommasandra Industrial Area', verificationLevel: 3, rating: 4.8, jobsCompleted: 246, experienceYears: 13, distanceKm: 3.8, etaMinutes: 18, baseRateInr: 1500, badges: ['IBR Class-I Licensed', 'Thermax Specialist', 'Polygon NFT #604'], keywords: ['boiler', 'steam', 'furnace', 'kiln', 'heat', 'treatment', 'turbine', 'pipe', 'piping', 'water', 'treatment', 'ro', 'etp', 'vacuum', 'electroplating']),
  CatalogTechnician(id: 204, fullName: 'Vinayak Deshpande', sector: 'INDUSTRIAL', tradeTitle: 'Hydraulic Press, Pneumatics & Injection Moulding Specialist', cluster: 'Jigani Link Road', verificationLevel: 2, rating: 4.8, jobsCompleted: 195, experienceYears: 8, distanceKm: 2.9, etaMinutes: 15, baseRateInr: 1050, badges: ['L2 Verified', 'Rexroth & Eaton Certified', 'Zero Rework'], keywords: ['hydraulic', 'pneumatic', 'fluid', 'press', 'injection', 'moulding', 'rubber', 'pump', 'lubrication', 'oil', 'gear', 'gearbox', 'bearing', 'conveyor', 'belt']),
  CatalogTechnician(id: 205, fullName: 'Syed Mahmood Ali', sector: 'INDUSTRIAL', tradeTitle: 'HT/LT Switchgear, Transformer & 3-Phase Motor Specialist', cluster: 'Yeshwanthpur Industrial Hub', verificationLevel: 3, rating: 5.0, jobsCompleted: 389, experienceYears: 14, distanceKm: 2.1, etaMinutes: 13, baseRateInr: 1250, badges: ['CEA 415V/11kV Licensed', 'L3 Master', 'Polygon NFT #301'], keywords: ['electrical', 'electrician', 'motor', 'winding', 'induction', 'switchgear', 'transformer', 'generator', 'dg', 'diesel', 'ups', 'battery', 'control', 'panel', 'crane']),
  CatalogTechnician(id: 206, fullName: 'Prakash Shetty', sector: 'INDUSTRIAL', tradeTitle: 'Industrial HVAC, Chiller, Compressor & Refrigeration Tech', cluster: 'Whitefield EPIP Zone', verificationLevel: 2, rating: 4.8, jobsCompleted: 218, experienceYears: 7, distanceKm: 3.1, etaMinutes: 16, baseRateInr: 950, badges: ['L2 Verified', 'Ammonia & Chiller Certified', '98% On-Time'], keywords: ['ac', 'hvac', 'chiller', 'refrigeration', 'compressor', 'cooling', 'cold', 'air', 'vacuum']),
  CatalogTechnician(id: 207, fullName: 'Rameshwar Patil', sector: 'INDUSTRIAL', tradeTitle: 'Overhead EOT Crane, Forklift, Welder & Heavy Fitter', cluster: 'Peenya 3rd Phase', verificationLevel: 2, rating: 4.7, jobsCompleted: 274, experienceYears: 10, distanceKm: 1.9, etaMinutes: 12, baseRateInr: 900, badges: ['L2 Verified', 'ASNT / MIG-TIG Certified', 'Crane Licensed'], keywords: ['crane', 'hoist', 'forklift', 'welder', 'welding', 'arc', 'mig', 'tig', 'sheet', 'metal', 'fitter', 'conveyor', 'belt', 'ndt', 'x-ray', 'vibration', 'predictive']),
  CatalogTechnician(id: 208, fullName: 'Deepak Kulkarni', sector: 'INDUSTRIAL', tradeTitle: 'ISO Vibration Analyst, NDT & Predictive Reliability Engineer', cluster: 'Electronic City Phase 1', verificationLevel: 3, rating: 4.9, jobsCompleted: 164, experienceYears: 12, distanceKm: 4.2, etaMinutes: 19, baseRateInr: 1650, badges: ['ISO 18436 Cat-II', 'ASNT Level II NDT', 'Polygon NFT #712'], keywords: ['vibration', 'ndt', 'x-ray', 'radiography', 'predictive', 'preventive', 'zero', 'yield', 'calibration', 'quality', 'bearing', 'turbine', 'spindle', 'oil']),
  CatalogTechnician(id: 301, fullName: 'Arun Prakash Nair', sector: 'AUTOMOBILE', tradeTitle: 'EV High-Voltage BMS, Battery Pack & Charger Specialist', cluster: 'Whitefield EV Corridor', verificationLevel: 3, rating: 4.9, jobsCompleted: 267, experienceYears: 7, distanceKm: 1.8, etaMinutes: 10, baseRateInr: 950, badges: ['EV HV Class-0 Certified', 'Tata/MG/Ola/Ather', 'Polygon NFT #810'], keywords: ['ev', 'electric', 'battery', 'bms', 'charging', 'hybrid', 'zero', 'zev', 'adas', 'obd', 'diagnostics', 'ecu', 'electrician', 'wiring']),
  CatalogTechnician(id: 302, fullName: 'Santosh Kumar Yadav', sector: 'AUTOMOBILE', tradeTitle: '24/7 Highway SOS, Jumpstart, Tyre & Roadside Rescue Lead', cluster: 'ORR Silk Board / Marathahalli', verificationLevel: 2, rating: 4.9, jobsCompleted: 512, experienceYears: 9, distanceKm: 1.2, etaMinutes: 8, baseRateInr: 599, badges: ['60s SOS Responder', 'L2 Verified', '500+ Rescues'], keywords: ['roadside', 'battery', 'tyre', 'puncture', 'recovery', 'tow', 'brake', 'clutch', 'coolant', 'radiator', 'fuel', 'starter', 'alternator', 'general', 'car', 'four']),
  CatalogTechnician(id: 303, fullName: 'Imran Pasha', sector: 'AUTOMOBILE', tradeTitle: 'OBD-II ECU Diagnostics, Automatic Gearbox & Engine Master', cluster: 'Indiranagar / Koramangala', verificationLevel: 3, rating: 4.9, jobsCompleted: 384, experienceYears: 12, distanceKm: 2.5, etaMinutes: 13, baseRateInr: 899, badges: ['L3 Master Auto', 'DSG/CVT/AMT Expert', 'Polygon NFT #554'], keywords: ['engine', 'transmission', 'gearbox', 'obd', 'diagnostics', 'efi', 'injector', 'fuel', 'timing', 'differential', 'tuning', 'exhaust', 'petrol', 'diesel', 'multi-brand', 'maruti', 'tata', 'hyundai', 'vintage', 'pre-purchase', 'pdi', 'inspection', 'quality']),
  CatalogTechnician(id: 304, fullName: 'Naveen Gowda', sector: 'AUTOMOBILE', tradeTitle: 'Car AC, Auto Electrician, ADAS, Infotainment & Sunroof Tech', cluster: 'HSR Layout / BTM', verificationLevel: 2, rating: 4.8, jobsCompleted: 291, experienceYears: 8, distanceKm: 2.1, etaMinutes: 12, baseRateInr: 749, badges: ['L2 Verified', 'R134a / R1234yf AC', 'ADAS Calibration'], keywords: ['ac', 'electrician', 'wiring', 'harness', 'adas', 'infotainment', 'horn', 'lighting', 'xenon', 'led', 'headlight', 'power', 'window', 'lock', 'sunroof', 'airbag', 'seat', 'glass', 'windshield']),
  CatalogTechnician(id: 305, fullName: 'Mahesh Babu R.', sector: 'AUTOMOBILE', tradeTitle: '2-Wheeler, Scooter & Royal Enfield Bullet Master Mechanic', cluster: 'Jayanagar / Rajajinagar', verificationLevel: 2, rating: 4.9, jobsCompleted: 640, experienceYears: 11, distanceKm: 1.4, etaMinutes: 9, baseRateInr: 399, badges: ['Royal Enfield Specialist', '640+ Bikes Fixed', '4.9★ Rated'], keywords: ['bike', 'two', 'wheeler', 'scooter', 'motor', 'cycle', 'royal', 'enfield', 'carburettor', 'spark', 'plug', 'ignition', 'chain', 'activa', 'jupiter']),
  CatalogTechnician(id: 306, fullName: 'Venkatesh Murthy', sector: 'AUTOMOBILE', tradeTitle: 'Heavy Truck, LCV Fleet, Tractor & BS6 Diesel Specialist', cluster: 'Nelamangala / Peenya Bypass', verificationLevel: 3, rating: 4.8, jobsCompleted: 318, experienceYears: 15, distanceKm: 3.4, etaMinutes: 17, baseRateInr: 1100, badges: ['BS6 Commercial Certified', 'L3 Master', 'Fleet SLA'], keywords: ['truck', 'heavy', 'commercial', 'lcv', 'tractor', 'diesel', 'crane', 'hydraulic', 'leaf', 'spring', 'fleet', 'yard', 'cng', 'lpg', 'jeep', '4x4', 'off-road']),
  CatalogTechnician(id: 307, fullName: 'Harish Chandra S.', sector: 'AUTOMOBILE', tradeTitle: 'Suspension, Steering, Wheel Alignment, Denting & Body Tech', cluster: 'Hebbal / Yelahanka', verificationLevel: 2, rating: 4.8, jobsCompleted: 229, experienceYears: 9, distanceKm: 2.8, etaMinutes: 15, baseRateInr: 699, badges: ['L2 Verified', '4-Wheel Alignment', '3M Body Certified'], keywords: ['suspension', 'alignment', 'balancing', 'steering', 'knuckle', 'wheel', 'hub', 'bearing', 'brake', 'dent', 'body', 'paint', 'panel', 'beater', 'upholstery', 'underbody', 'nvh', 'reconditioning']),
  CatalogTechnician(id: 401, fullName: 'Mohammed Irfan Khan', sector: 'ELECTRONICS', tradeTitle: 'L3 Inverter Split/Cassette AC, Fridge & Cooling Specialist', cluster: 'Indiranagar / Koramangala', verificationLevel: 3, rating: 4.9, jobsCompleted: 478, experienceYears: 10, distanceKm: 1.5, etaMinutes: 10, baseRateInr: 549, badges: ['L3 Master HVAC', 'R32/R410a Certified', 'Polygon NFT #188'], keywords: ['ac', 'split', 'window', 'central', 'cassette', 'cooler', 'refrigerator', 'fridge', 'dispenser', 'stabilizer', 'heater', 'geyser', 'fan']),
  CatalogTechnician(id: 402, fullName: 'Suresh Reddy V.', sector: 'ELECTRONICS', tradeTitle: 'Washing Machine, Dishwasher, Microwave & Kitchen Appliance Pro', cluster: 'BTM / HSR / Bellandur', verificationLevel: 2, rating: 4.8, jobsCompleted: 392, experienceYears: 8, distanceKm: 1.9, etaMinutes: 12, baseRateInr: 499, badges: ['Bosch/LG/IFB Trained', '90-Day Spare Warranty', 'L2 Verified'], keywords: ['washing', 'machine', 'dishwasher', 'microwave', 'otg', 'oven', 'chimney', 'hood', 'cooktop', 'hob', 'induction', 'gas', 'stove', 'coffee', 'mixer', 'juicer', 'grinder', 'food', 'processor', 'toaster', 'iron', 'vacuum', 'water', 'purifier', 'ro', 'geyser']),
  CatalogTechnician(id: 403, fullName: 'Anand Kumar Jain', sector: 'ELECTRONICS', tradeTitle: 'Chip-Level Laptop, Desktop Motherboard, PCB & Data Recovery', cluster: 'SP Road / Jayanagar', verificationLevel: 3, rating: 4.9, jobsCompleted: 534, experienceYears: 12, distanceKm: 2.2, etaMinutes: 14, baseRateInr: 699, badges: ['BGA Reballing Master', 'Privacy Data Lock', 'Polygon NFT #902'], keywords: ['laptop', 'computer', 'pc', 'hardware', 'pcb', 'motherboard', 'keyboard', 'monitor', 'data', 'recovery', 'hdd', 'ssd', 'printer', 'office', 'pos', 'projector', 'gaming', 'console', 'xbox', 'playstation', 'ultrasonic', 'weighing', 'scale', 'quality', 'zero']),
  CatalogTechnician(id: 404, fullName: 'Faisal Ahmed', sector: 'ELECTRONICS', tradeTitle: 'Smartphone, iPhone, Tablet, Smartwatch & Camera Specialist', cluster: 'Koramangala / MG Road', verificationLevel: 2, rating: 4.9, jobsCompleted: 612, experienceYears: 7, distanceKm: 1.3, etaMinutes: 9, baseRateInr: 449, badges: ['Micro-Soldering L2', '30-Min Doorstep Screen', 'Data-Safe'], keywords: ['mobile', 'phone', 'smartphone', 'screen', 'iphone', 'tablet', 'ipad', 'watch', 'smart', 'battery', 'power', 'bank', 'bluetooth', 'earphone', 'dslr', 'camera']),
  CatalogTechnician(id: 405, fullName: 'Raghavendra Rao', sector: 'ELECTRONICS', tradeTitle: 'LED/OLED/Smart TV, Home Theatre, Audio & DTH Specialist', cluster: 'Malleshwaram / Vijayanagar', verificationLevel: 2, rating: 4.8, jobsCompleted: 345, experienceYears: 11, distanceKm: 2.4, etaMinutes: 14, baseRateInr: 549, badges: ['Sony/Samsung/LG Panel', 'L2 Verified', '4.8★ Rated'], keywords: ['tv', 'led', 'lcd', 'oled', 'smart', 'plasma', 'youtube', 'audio', 'home', 'theatre', 'music', 'speaker', 'antenna', 'dth', 'set-top', 'vsat', 'satellite']),
  CatalogTechnician(id: 406, fullName: 'Kiran Kumar B.', sector: 'ELECTRONICS', tradeTitle: 'CCTV, Smart Home, WiFi Network, Solar Inverter & UPS Engineer', cluster: 'Whitefield / Electronic City', verificationLevel: 3, rating: 4.9, jobsCompleted: 286, experienceYears: 9, distanceKm: 2.0, etaMinutes: 13, baseRateInr: 649, badges: ['L3 Systems Engineer', 'Hikvision & APC Certified', 'Polygon NFT #415'], keywords: ['cctv', 'security', 'camera', 'biometric', 'safe', 'locker', 'home', 'automation', 'intercom', 'doorbell', 'wireless', 'router', 'wifi', 'modem', 'network', 'epabx', 'voip', 'landline', 'telephone', 'ups', 'inverter', 'solar', 'panel', 'flood', 'light']),
];

List<AtoZSpecialty> searchAtoZSpecialties(String query, {String? sector, int limit = 20}) {
  final q = query.trim().toLowerCase();
  final base = (sector != null && sector.isNotEmpty && sector != 'ALL')
      ? kAtoZSpecialties.where((e) => e.sector == sector).toList()
      : kAtoZSpecialties;
  if (q.isEmpty) return base.take(limit).toList();

  final tokens = q.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
  final scored = <MapEntry<AtoZSpecialty, int>>[];
  for (final item in base) {
    final titleLow = item.title.toLowerCase();
    final fixesLow = item.fixes.toLowerCase();
    final hay = '$titleLow $fixesLow ${item.industryContext.toLowerCase()} ${item.tag.toLowerCase()}';
    var score = 0;
    if (titleLow.startsWith(q)) score += 100;
    else if (titleLow.contains(q)) score += 60;
    if (fixesLow.contains(q)) score += 35;
    for (final t in tokens) {
      if (titleLow.contains(t)) score += 25;
      else if (hay.contains(t)) score += 12;
    }
    if (score > 0) scored.add(MapEntry(item, score));
  }
  scored.sort((a, b) {
    final cmp = b.value.compareTo(a.value);
    return cmp != 0 ? cmp : a.key.title.compareTo(b.key.title);
  });
  return scored.take(limit).map((e) => e.key).toList();
}

class DomainScoreBreakdown {
  final double totalScore;
  final double distanceWeight;
  final double skillWeight;
  final double distancePoints;
  final double skillPoints;
  final String weightProfile; // '40/60', '60/40', '35/65'
  final bool hasExactSkill;

  const DomainScoreBreakdown({
    required this.totalScore,
    required this.distanceWeight,
    required this.skillWeight,
    required this.distancePoints,
    required this.skillPoints,
    required this.weightProfile,
    required this.hasExactSkill,
  });
}

class ScoredCatalogTechnician {
  final CatalogTechnician technician;
  final DomainScoreBreakdown breakdown;

  const ScoredCatalogTechnician({
    required this.technician,
    required this.breakdown,
  });
}

double _round2(double v) => (v * 100.0).round() / 100.0;

bool _matchesKeywordToken(String haystack, String keyword) {
  final escaped = RegExp.escape(keyword.trim());
  if (escaped.isEmpty) return false;
  return RegExp('\\b$escaped\\b', caseSensitive: false).hasMatch(haystack);
}

/// Exact mirror of Spring Boot `ScoringEngine.java`:
/// - INDUSTRIAL:  40% Distance + 60% Skill & Certification
/// - AUTOMOBILE:  60% Distance + 40% Skill (roadside urgency)
/// - ELECTRONICS: 35% Distance + 65% Skill (board-level precision)
DomainScoreBreakdown computeDomainMatchScore(
  CatalogTechnician tech, {
  required String sector,
  required bool hasExactSkill,
  bool hasCertifiedSkill = false,
  double maxRadiusKm = 15.0,
}) {
  final norm = sector.trim().toUpperCase();
  double distanceWeight = 40.0;
  double skillWeight = 60.0;
  String profile = '40/60';
  if (norm == 'AUTOMOBILE' || norm == 'AUTOMOTIVE') {
    distanceWeight = 60.0;
    skillWeight = 40.0;
    profile = '60/40';
  } else if (norm == 'ELECTRONICS') {
    distanceWeight = 35.0;
    skillWeight = 65.0;
    profile = '35/65';
  }

  final distRatio = (1.0 - (tech.distanceKm / maxRadiusKm)).clamp(0.0, 1.0);
  final distancePoints = _round2(distRatio * distanceWeight);

  double rawSkill = hasExactSkill ? (0.75 * skillWeight) : ((25.0 / 60.0) * skillWeight);
  if (hasCertifiedSkill || tech.verificationLevel >= 3) {
    rawSkill += 0.25 * skillWeight;
  }
  final skillPoints = _round2(rawSkill);

  final ratingBonus = ((tech.rating - 3.5) * 4.0).clamp(0.0, 10.0);
  final expBonus = (tech.experienceYears * 0.5).clamp(0.0, 5.0);
  final responseBonus = tech.etaMinutes <= 25 ? 4.0 : 1.0;
  final total = _round2((distancePoints + skillPoints + ratingBonus + expBonus + responseBonus).clamp(1.0, 100.0));

  return DomainScoreBreakdown(
    totalScore: total,
    distanceWeight: distanceWeight,
    skillWeight: skillWeight,
    distancePoints: distancePoints,
    skillPoints: skillPoints,
    weightProfile: profile,
    hasExactSkill: hasExactSkill,
  );
}

const Set<String> _kGenericCatalogKeywords = {
  'battery',
  'motor',
  'machine',
  'car',
  'four',
  'two',
  'general',
  'power',
  'water',
  'air',
  'heat',
  'oil',
  'gas',
  'light',
  'smart',
  'home',
  'office',
  'quality',
  'zero',
  'panel',
  'control',
  'metal',
  'sheet',
  'bearing',
  'belt',
  'pipe',
  'screen',
  'watch',
  'scale',
  'gear',
  'cycle',
  'fitting',
  'repair',
  'service',
  'preventive',
  'predictive',
  'calibration',
  'diagnostics',
  'electrician',
  'wiring',
  'inspection',
  'system',
  'systems',
};

RegExp? _mandatoryCredentialPattern(String certification) {
  final cert = certification.trim().toLowerCase();
  if (cert.isEmpty || cert == 'uptime verified') return null;
  if (cert.contains('ibr')) return RegExp(r'\bibr\b', caseSensitive: false);
  if (cert.contains('hv ev') || cert.contains('high-voltage')) {
    return RegExp(r'\bev\s*hv\b|\bhigh-voltage\b', caseSensitive: false);
  }
  if (cert.contains('asnt level ii')) {
    return RegExp(r'\basnt\s+level\s+ii\b', caseSensitive: false);
  }
  if (cert.contains('asnt')) return RegExp(r'\basnt\b', caseSensitive: false);
  if (cert.contains('18436')) return RegExp(r'\biso\s*18436\b', caseSensitive: false);
  if (cert.contains('r32')) return RegExp(r'\br32\b', caseSensitive: false);
  if (cert.contains('crane')) return RegExp(r'\bcrane\s+licensed\b', caseSensitive: false);
  if (cert.contains('barc')) return RegExp(r'\bbarc\b', caseSensitive: false);
  return null;
}

bool _techMeetsCredential(CatalogTechnician tech, RegExp pattern) {
  final credentialText = '${tech.tradeTitle} ${tech.badges.join(' ')}';
  return pattern.hasMatch(credentialText);
}

List<ScoredCatalogTechnician> matchScoredTechniciansForSpecialty(AtoZSpecialty item, {int limit = 4}) {
  final primaryTarget = '${item.title} ${item.tag.replaceAll('_', ' ')}'.toLowerCase();
  final fullHay = '$primaryTarget ${item.fixes}'.toLowerCase();
  final isEvHighVoltageSpecialty = RegExp(
    r'\b(ev|electric vehicle|high-voltage|bms|evse|zev)\b',
    caseSensitive: false,
  ).hasMatch(fullHay);
  final mandatoryCredential = _mandatoryCredentialPattern(item.certification);

  final sectorTechs = kCatalogTechnicians.where((t) {
    if (t.sector != item.sector) return false;
    if (mandatoryCredential != null && !_techMeetsCredential(t, mandatoryCredential)) return false;
    return true;
  }).toList();

  final scored = sectorTechs.map((tech) {
    final techIdentity = '${tech.tradeTitle} ${tech.badges.join(' ')}'.toLowerCase();
    final specificPrimaryHits = tech.keywords
        .where((kw) => !_kGenericCatalogKeywords.contains(kw.toLowerCase()) && _matchesKeywordToken(primaryTarget, kw))
        .length;
    final specificFullHits = tech.keywords
        .where((kw) => !_kGenericCatalogKeywords.contains(kw.toLowerCase()) && _matchesKeywordToken(fullHay, kw))
        .length;
    final genericFullHits = tech.keywords
        .where((kw) => _kGenericCatalogKeywords.contains(kw.toLowerCase()) && _matchesKeywordToken(fullHay, kw))
        .length;
    final tradeTitleOverlap = tech.keywords.any(
      (kw) =>
          !_kGenericCatalogKeywords.contains(kw.toLowerCase()) &&
          _matchesKeywordToken(techIdentity, kw) &&
          _matchesKeywordToken(fullHay, kw),
    );

    bool hasExact = specificPrimaryHits > 0 || (specificFullHits >= 2 && tradeTitleOverlap);
    if (isEvHighVoltageSpecialty &&
        !RegExp(r'\b(ev|high-voltage|bms)\b', caseSensitive: false).hasMatch(techIdentity)) {
      hasExact = false;
    }

    final hasCert = hasExact && (mandatoryCredential != null || tech.verificationLevel >= 3);
    final breakdown = computeDomainMatchScore(
      tech,
      sector: item.sector,
      hasExactSkill: hasExact,
      hasCertifiedSkill: hasCert,
    );
    final relevanceTieBreaker = (specificFullHits * 0.8 + genericFullHits * 0.2).clamp(0.0, 3.5);
    final sortKey = breakdown.totalScore + relevanceTieBreaker;
    return MapEntry(ScoredCatalogTechnician(technician: tech, breakdown: breakdown), sortKey);
  }).toList();
  scored.sort((a, b) {
    final cmp = b.value.compareTo(a.value);
    if (cmp != 0) return cmp;
    final distCmp = a.key.technician.distanceKm.compareTo(b.key.technician.distanceKm);
    return distCmp != 0 ? distCmp : a.key.technician.id.compareTo(b.key.technician.id);
  });
  return scored.take(limit).map((e) => e.key).toList();
}

List<CatalogTechnician> matchTechniciansForSpecialty(AtoZSpecialty item, {int limit = 4}) {
  return matchScoredTechniciansForSpecialty(item, limit: limit).map((e) => e.technician).toList();
}
