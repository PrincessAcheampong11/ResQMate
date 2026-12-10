import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/services/authority_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/resqmate_3d.dart';

class AuthorityShieldScreen extends StatefulWidget {
  const AuthorityShieldScreen({super.key});

  @override
  State<AuthorityShieldScreen> createState() => _AuthorityShieldScreenState();
}

class _AuthorityShieldScreenState extends State<AuthorityShieldScreen> {
  List<AuthorityItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    final items = await AuthorityService.checkAll();
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  Future<void> _grantAll() async {
    await AuthorityService.requestAllCritical();
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final grantedCount = _items.where((i) => i.granted).length;
    final pct = _items.isEmpty ? 0 : ((grantedCount / _items.length) * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Autonomous Authority'),
        actions: [
          IconButton(
            tooltip: 'Open System App Settings',
            icon: const Icon(Icons.settings_applications_rounded),
            onPressed: () => openAppSettings(),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Tilt3DCard(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.navy, Color(0xFF14387A)],
                  ),
                  borderColor: Colors.transparent,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.security_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Barrier-Bypass Readiness',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '$pct% Authorized ($grantedCount/${_items.length})',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: _items.isEmpty ? 0 : grantedCount / _items.length,
                          minHeight: 8,
                          backgroundColor: Colors.white24,
                          color: pct >= 75 ? AppColors.green : AppColors.red,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.red,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _grantAll,
                          icon: const Icon(Icons.bolt_rounded),
                          label: const Text(
                            'Grant All Autonomous Permissions',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'System Overrides & Special Access',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 10),
                ..._items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Tilt3DCard(
                      onTap: () async {
                        await AuthorityService.requestOne(item.permission);
                        await _refresh();
                      },
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: item.granted
                                ? AppColors.greenSoft
                                : AppColors.red.withValues(alpha: 0.12),
                            child: Icon(
                              item.granted
                                  ? Icons.verified_rounded
                                  : Icons.lock_open_rounded,
                              color: item.granted ? AppColors.green : AppColors.red,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navy,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.bypasses,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: item.granted
                                  ? AppColors.greenSoft
                                  : AppColors.navy.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              item.granted ? 'Active' : 'Enable',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: item.granted
                                    ? AppColors.green
                                    : AppColors.navy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Tip: On Android 14+, also enable "Full screen notifications" and set Battery to "Unrestricted" in System Settings. On iOS, enable Time-Sensitive & Critical Alerts once approved on your Apple Developer account.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
    );
  }
}
