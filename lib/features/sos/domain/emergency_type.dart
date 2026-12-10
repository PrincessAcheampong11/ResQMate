import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class EmergencyCategory {
  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final bool isQuickAction;

  const EmergencyCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    this.isQuickAction = true,
  });
}

const List<EmergencyCategory> kEmergencyCategories = [
  EmergencyCategory(
    id: 'medical',
    title: 'Medical Emergencies',
    icon: Icons.medical_services_rounded,
    color: AppColors.red,
  ),
  EmergencyCategory(
    id: 'fire',
    title: 'Fire Outbreaks',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFE65100),
  ),
  EmergencyCategory(
    id: 'road',
    title: 'Road/Transportation Accidents',
    icon: Icons.directions_car_rounded,
    color: AppColors.navy,
  ),
  EmergencyCategory(
    id: 'theft',
    title: 'Theft/Robbery',
    icon: Icons.gpp_maybe_rounded,
    color: AppColors.navyDark,
  ),
  EmergencyCategory(
    id: 'assault',
    title: 'Physical Assault',
    icon: Icons.front_hand_rounded,
    color: AppColors.red,
  ),
  EmergencyCategory(
    id: 'harassment',
    title: 'Sexual Harassment/Violence',
    icon: Icons.shield_rounded,
    color: AppColors.navy,
  ),
  EmergencyCategory(
    id: 'security',
    title: 'Security Threats',
    icon: Icons.verified_user_rounded,
    color: AppColors.green,
    isQuickAction: false,
  ),
  EmergencyCategory(
    id: 'other',
    title: 'Other',
    icon: Icons.more_horiz_rounded,
    color: AppColors.green,
    isQuickAction: false,
  ),
];

class EmergencyRequestItem {
  final String id;
  final EmergencyCategory category;
  final String details;
  final String timeLabel;
  final String status;

  const EmergencyRequestItem({
    required this.id,
    required this.category,
    required this.details,
    required this.timeLabel,
    required this.status,
  });
}

class MessageItem {
  final String sender;
  final String preview;
  final String timeLabel;
  final bool isAlert;

  const MessageItem({
    required this.sender,
    required this.preview,
    required this.timeLabel,
    this.isAlert = false,
  });
}
