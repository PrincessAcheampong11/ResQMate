import 'package:flutter/material.dart';
import '../../../core/services/authority_service.dart';
import '../../../core/services/autonomous_sos_engine.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/resqmate_3d.dart';
import '../../../core/widgets/resqmate_branding.dart';
import '../../auth/presentation/login_screen.dart';
import '../../authority/presentation/authority_shield_screen.dart';
import '../../directory/presentation/emergency_directory_screen.dart';
import '../domain/emergency_type.dart';
import 'emergency_request_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  String _requestFilter = 'All';
  bool _instantDispatching = false;
  bool _isOnline = true;
  int _authorityPercent = 0;

  final List<EmergencyRequestItem> _requests = [
    EmergencyRequestItem(
      id: 'RM-1042',
      category: kEmergencyCategories[0],
      details: 'Medical assistance requested near campus block.',
      timeLabel: 'Today, 9:15 AM',
      status: 'Active',
    ),
    EmergencyRequestItem(
      id: 'RM-1038',
      category: kEmergencyCategories[1],
      details: 'Small electrical fire reported.',
      timeLabel: 'Yesterday, 7:20 PM',
      status: 'Resolved',
    ),
    EmergencyRequestItem(
      id: 'RM-1029',
      category: kEmergencyCategories[2],
      details: 'Minor road collision near main gate.',
      timeLabel: 'Nov 20, 2026 • 4:30 PM',
      status: 'Resolved',
    ),
  ];

  final List<MessageItem> _messages = [
    const MessageItem(
      sender: 'ResQMate Alert',
      preview: 'Your request for Medical Emergency was received.',
      timeLabel: '9:20 AM',
      isAlert: true,
    ),
    const MessageItem(
      sender: 'Responder',
      preview: 'We are on our way. Stay calm.',
      timeLabel: '8:12 AM',
    ),
    const MessageItem(
      sender: 'ResQMate',
      preview: 'Your request has been resolved.',
      timeLabel: 'Nov 20',
      isAlert: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadTelemetry();
  }

  Future<void> _loadTelemetry() async {
    final online = await AutonomousSosEngine.checkOnline();
    final items = await AuthorityService.checkAll();
    final granted = items.where((i) => i.granted).length;
    if (!mounted) return;
    setState(() {
      _isOnline = online;
      _authorityPercent = items.isEmpty ? 0 : ((granted / items.length) * 100).round();
    });
  }

  Future<void> _triggerInstantAutonomousSos() async {
    if (_instantDispatching) return;
    setState(() => _instantDispatching = true);
    final dispatch = await AutonomousSosEngine.dispatch(
      categoryTitle: 'Instant High-Priority SOS',
      details: 'Triggered via 3D Hold-to-Dispatch panic beacon.',
    );
    if (!mounted) return;
    setState(() {
      _instantDispatching = false;
      _isOnline = dispatch.isOnline;
      _requests.insert(
        0,
        EmergencyRequestItem(
          id: dispatch.incidentId,
          category: kEmergencyCategories.first,
          details: dispatch.deliveryTier,
          timeLabel: 'Just now • ${dispatch.coordinatesLabel}',
          status: dispatch.isOnline ? 'Active' : 'Queued Offline',
        ),
      );
      _messages.insert(
        0,
        MessageItem(
          sender: 'ResQMate Autonomous SOS',
          preview: 'ID #${dispatch.incidentId} • ${dispatch.coordinatesLabel}',
          timeLabel: 'Just now',
          isAlert: true,
        ),
      );
    });
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RequestSentScreen(dispatchResult: dispatch),
      ),
    );
  }

  Future<void> _openEmergencyFlow([EmergencyCategory? category]) async {
    final result = await Navigator.of(context).push<EmergencyRequestItem>(
      MaterialPageRoute(
        builder: (_) => EmergencyRequestScreen(initialCategory: category),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _requests.insert(0, result);
        _messages.insert(
          0,
          MessageItem(
            sender: 'ResQMate Alert',
            preview: 'Your request for ${result.category.title} is ${result.status}.',
            timeLabel: 'Just now',
            isAlert: true,
          ),
        );
        _tabIndex = 2;
      });
    }
  }

  Future<void> _openAuthorityShield() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AuthorityShieldScreen()),
    );
    await _loadTelemetry();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeTab(),
      const EmergencyDirectoryScreen(),
      _buildMyRequestsTab(),
      _buildMessagesTab(),
      _buildMoreTab(),
    ];

    return Scaffold(
      body: pages[_tabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.red.withValues(alpha: 0.14),
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.navy),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.phone_in_talk_outlined),
            selectedIcon: Icon(Icons.phone_in_talk_rounded, color: AppColors.red),
            label: 'Numbers',
          ),
          const NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment_rounded, color: AppColors.red),
            label: 'Requests',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('${_messages.length}'),
              backgroundColor: AppColors.red,
              child: const Icon(Icons.chat_bubble_outline_rounded),
            ),
            selectedIcon: const Icon(Icons.chat_bubble_rounded, color: AppColors.red),
            label: 'Messages',
          ),
          const NavigationDestination(
            icon: Icon(Icons.menu_rounded),
            selectedIcon: Icon(Icons.menu_rounded, color: AppColors.navy),
            label: 'More',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    final quickActions = kEmergencyCategories.where((c) => c.isQuickAction).toList();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.shield_rounded),
          tooltip: 'Autonomous Authority',
          onPressed: _openAuthorityShield,
        ),
        title: const ResQMateWordmark(fontSize: 22, lightMode: true),
        actions: [
          IconButton(
            onPressed: () => AutonomousSosEngine.dialNumber('112'),
            tooltip: 'Quick Dial 112',
            icon: const Icon(Icons.call_rounded, color: Colors.white),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              onPressed: () => setState(() => _tabIndex = 3),
              icon: Badge(
                label: Text('${_messages.length}'),
                backgroundColor: AppColors.red,
                child: const Icon(Icons.notifications_none_rounded),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Live Connectivity + Authority Status Strip
          Tilt3DCard(
            onTap: _openAuthorityShield,
            gradient: const LinearGradient(
              colors: [AppColors.navy, Color(0xFF153775)],
            ),
            borderColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  _isOnline ? Icons.wifi_tethering_rounded : Icons.wifi_off_rounded,
                  color: _isOnline ? const Color(0xFF4ADE80) : const Color(0xFFFBBF24),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isOnline
                            ? 'Live Dispatch Online • Authority $_authorityPercent%'
                            : 'Offline Guard Active • SMS & 112 Ready',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                      const Text(
                        'Tap to maximize OS bypass & emergency permissions',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white70),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // 3D Volumetric SOS Panic Beacon
          Volumetric3DSosButton(
            onInstantSos: _triggerInstantAutonomousSos,
            onChooseCategory: () => _openEmergencyFlow(),
            isDispatching: _instantDispatching,
          ),
          const SizedBox(height: 12),
          // Quick 1-Tap Ghana Hotlines Strip
          Row(
            children: [
              _hotlinePill('112', 'All', AppColors.red),
              const SizedBox(width: 8),
              _hotlinePill('191', 'Police', AppColors.navy),
              const SizedBox(width: 8),
              _hotlinePill('192', 'Fire', const Color(0xFFE65100)),
              const SizedBox(width: 8),
              _hotlinePill('193', 'Amb.', AppColors.green),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            '3D Quick Actions',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: quickActions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.5,
            ),
            itemBuilder: (_, index) {
              final item = quickActions[index];
              return Tilt3DCard(
                onTap: () => _openEmergencyFlow(item),
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.icon, color: item.color, size: 30),
                    const SizedBox(height: 8),
                    Text(
                      item.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _hotlinePill(String code, String label, Color color) {
    return Expanded(
      child: Tilt3DCard(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        color: color,
        borderColor: Colors.transparent,
        onTap: () => AutonomousSosEngine.dialNumber(code),
        child: Column(
          children: [
            Text(
              code,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyRequestsTab() {
    final filters = ['All', 'Active', 'Resolved'];
    final visible = _requestFilter == 'All'
        ? _requests
        : _requests.where((r) => r.status.contains(_requestFilter)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Requests')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: filters.map((f) {
                final active = _requestFilter == f;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Center(
                        child: Text(
                          f,
                          style: TextStyle(
                            color: active ? Colors.white : AppColors.navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      selected: active,
                      selectedColor: AppColors.red,
                      backgroundColor: Colors.white,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _requestFilter = f),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: visible.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, index) {
                final req = visible[index];
                final isActive = req.status != 'Resolved';
                return Tilt3DCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: req.category.color.withValues(alpha: 0.12),
                        child: Icon(req.category.icon, color: req.category.color),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              req.category.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              req.timeLabel,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: isActive ? AppColors.greenSoft : const Color(0xFFE8EEF5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          req.status,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: isActive ? AppColors.green : AppColors.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesTab() {
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _messages.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (_, index) {
          final msg = _messages[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            leading: CircleAvatar(
              backgroundColor: msg.isAlert
                  ? AppColors.red.withValues(alpha: 0.12)
                  : AppColors.navy.withValues(alpha: 0.12),
              child: Icon(
                msg.isAlert ? Icons.campaign_rounded : Icons.person_rounded,
                color: msg.isAlert ? AppColors.red : AppColors.navy,
              ),
            ),
            title: Text(
              msg.sender,
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy),
            ),
            subtitle: Text(
              msg.preview,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Text(
              msg.timeLabel,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMoreTab() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
            color: AppColors.navy,
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white24,
                  child: Text(
                    'PA',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
                SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Princess Acheampong',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Student • Autonomous Mode',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                ListTile(
                  leading: const Icon(Icons.security_rounded, color: AppColors.red),
                  title: const Text(
                    'Autonomous Authority & Bypass Center',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('Current readiness: $_authorityPercent%'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _openAuthorityShield,
                ),
                ListTile(
                  leading: const Icon(Icons.phone_in_talk_rounded, color: AppColors.navy),
                  title: const Text(
                    'All Ghana Emergency Numbers',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => setState(() => _tabIndex = 1),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: AppColors.red),
                  title: const Text(
                    'Log Out',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.red,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
          const WaveAccentBar(height: 82),
        ],
      ),
    );
  }
}

