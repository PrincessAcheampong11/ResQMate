import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class EmergencyNumberEntry {
  final String name;
  final String number;
  final String? altNumber;
  final String category;
  final String description;
  final bool tollFree;
  final IconData icon;
  final Color color;

  const EmergencyNumberEntry({
    required this.name,
    required this.number,
    this.altNumber,
    required this.category,
    required this.description,
    this.tollFree = false,
    required this.icon,
    required this.color,
  });
}

const List<EmergencyNumberEntry> kEmergencyDirectory = [
  EmergencyNumberEntry(
    name: 'National Unified Emergency',
    number: '112',
    category: 'National',
    description: '24/7 Police, Fire, Ambulance & Disaster dispatch across all networks.',
    tollFree: true,
    icon: Icons.emergency_rounded,
    color: AppColors.red,
  ),
  EmergencyNumberEntry(
    name: 'Ghana Police Service & MTTD',
    number: '191',
    altNumber: '18555',
    category: 'Security',
    description: 'Active crime, robbery, physical threats, and traffic emergencies.',
    tollFree: true,
    icon: Icons.local_police_rounded,
    color: AppColors.navy,
  ),
  EmergencyNumberEntry(
    name: 'Ghana National Fire Service',
    number: '192',
    altNumber: '0302772446',
    category: 'Fire & Rescue',
    description: 'Building, vehicle, market fires, trapped persons & rescue.',
    tollFree: true,
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFE65100),
  ),
  EmergencyNumberEntry(
    name: 'National Ambulance Service',
    number: '193',
    altNumber: '112',
    category: 'Medical',
    description: '24/7 medical emergencies, trauma care & ambulance transport.',
    tollFree: true,
    icon: Icons.medical_services_rounded,
    color: AppColors.red,
  ),
  EmergencyNumberEntry(
    name: 'NADMO Disaster Response',
    number: '0291913077',
    altNumber: '0302964884',
    category: 'Disaster',
    description: '24/7 floods, structural collapse & national disaster coordination.',
    icon: Icons.flood_rounded,
    color: AppColors.green,
  ),
  EmergencyNumberEntry(
    name: 'DOVVSU (Domestic & Sexual Violence)',
    number: '+233302682007',
    altNumber: '+233551000900',
    category: 'Security',
    description: 'Domestic violence, sexual assault, abuse & child protection.',
    icon: Icons.shield_rounded,
    color: AppColors.navy,
  ),
  EmergencyNumberEntry(
    name: 'ECG 24/7 Electrical Hazard Line',
    number: '0302611611',
    altNumber: '*226#',
    category: 'Utilities',
    description: 'Downed live wires, sparking poles, transformer fires & outages.',
    icon: Icons.bolt_rounded,
    color: Color(0xFFD97706),
  ),
  EmergencyNumberEntry(
    name: 'Ghana Water (GWCL) Emergency',
    number: '+233302221824',
    altNumber: '+233207385087',
    category: 'Utilities',
    description: 'Major pipe bursts, flooding mains & water supply emergencies.',
    icon: Icons.water_drop_rounded,
    color: Color(0xFF0284C7),
  ),
  EmergencyNumberEntry(
    name: 'Mental Health Support Line',
    number: '0800678678',
    altNumber: '0800800800',
    category: 'Medical',
    description: 'Toll-free crisis counseling & Helpline of Hope.',
    tollFree: true,
    icon: Icons.psychology_rounded,
    color: AppColors.green,
  ),
  EmergencyNumberEntry(
    name: 'National Road Safety Authority',
    number: '+233302965110',
    category: 'Disaster',
    description: 'Major highway incidents and road hazard reporting.',
    icon: Icons.directions_car_rounded,
    color: AppColors.navyDark,
  ),
  EmergencyNumberEntry(
    name: 'Greater Accra Regional (Ridge) Hospital',
    number: '+233302221405',
    category: 'Medical',
    description: '24-hour Accident & Emergency triage in North Ridge, Accra.',
    icon: Icons.local_hospital_rounded,
    color: AppColors.red,
  ),
  EmergencyNumberEntry(
    name: 'Nyaho Medical Centre Emergency',
    number: '+233302775347',
    category: 'Medical',
    description: '24-hour emergency trauma & ambulance coordination in Accra.',
    icon: Icons.local_hospital_rounded,
    color: AppColors.red,
  ),
  EmergencyNumberEntry(
    name: 'Accra Psychiatric Hospital',
    number: '+233302222641',
    category: 'Medical',
    description: 'Acute psychiatric emergency and crisis care.',
    icon: Icons.healing_rounded,
    color: AppColors.green,
  ),
];
