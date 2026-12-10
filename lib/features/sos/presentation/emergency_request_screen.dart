import 'package:flutter/material.dart';
import '../../../core/services/autonomous_sos_engine.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/resqmate_3d.dart';
import '../domain/emergency_type.dart';

class EmergencyRequestScreen extends StatefulWidget {
  final EmergencyCategory? initialCategory;
  const EmergencyRequestScreen({super.key, this.initialCategory});

  @override
  State<EmergencyRequestScreen> createState() => _EmergencyRequestScreenState();
}

class _EmergencyRequestScreenState extends State<EmergencyRequestScreen> {
  late EmergencyCategory _selected;
  final _detailsController = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialCategory ?? kEmergencyCategories.first;
  }

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _sending = true);
    final dispatch = await AutonomousSosEngine.dispatch(
      categoryTitle: _selected.title,
      details: _detailsController.text.trim(),
    );
    if (!mounted) return;
    setState(() => _sending = false);

    final request = EmergencyRequestItem(
      id: dispatch.incidentId,
      category: _selected,
      details: _detailsController.text.trim().isEmpty
          ? dispatch.deliveryTier
          : _detailsController.text.trim(),
      timeLabel: 'Just now • ${dispatch.coordinatesLabel}',
      status: dispatch.isOnline ? 'Active' : 'Queued Offline',
    );

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RequestSentScreen(dispatchResult: dispatch),
      ),
    );

    if (mounted) {
      Navigator.of(context).pop(request);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Request')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Select Emergency Type',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 10),
                ...kEmergencyCategories.map((cat) {
                  final isSelected = cat.id == _selected.id;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Tilt3DCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      borderColor: isSelected ? AppColors.green : AppColors.cardBorder,
                      onTap: () => setState(() => _selected = cat),
                      child: Row(
                        children: [
                          Icon(cat.icon, color: cat.color, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              cat.title,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? AppColors.green : Colors.grey.shade400,
                                width: isSelected ? 6 : 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
                const Text(
                  'Please describe the emergency',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _detailsController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Enter landmark or details (optional)...',
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _sending ? null : _submit,
                  icon: _sending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(
                    _sending ? 'Locking GPS & Dispatching...' : 'Send Autonomous SOS',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RequestSentScreen extends StatelessWidget {
  final SosDispatchResult dispatchResult;
  const RequestSentScreen({super.key, required this.dispatchResult});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: dispatchResult.isOnline ? AppColors.green : const Color(0xFFD97706),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.green.withValues(alpha: 0.35),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: Icon(
                  dispatchResult.isOnline ? Icons.check_rounded : Icons.wifi_off_rounded,
                  color: Colors.white,
                  size: 56,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                dispatchResult.isOnline ? 'Signal Dispatched!' : 'Queued Offline (Safe)',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'ID #${dispatchResult.incidentId} • ${dispatchResult.categoryTitle}\n'
                'GPS: ${dispatchResult.coordinatesLabel}\n'
                '${dispatchResult.deliveryTier}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.red,
                        side: const BorderSide(color: AppColors.red),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => AutonomousSosEngine.dialNumber('112'),
                      icon: const Icon(Icons.call_rounded, size: 18),
                      label: const Text(
                        'Call 112 Now',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.navy,
                        side: const BorderSide(color: AppColors.navy),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => AutonomousSosEngine.sendEmergencySms(
                        recipient: '112',
                        category: dispatchResult.categoryTitle,
                        coordinates: dispatchResult.coordinatesLabel,
                        mapsLink: dispatchResult.mapsLink,
                      ),
                      icon: const Icon(Icons.sms_rounded, size: 18),
                      label: const Text(
                        'SMS GPS Fallback',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'OK',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
