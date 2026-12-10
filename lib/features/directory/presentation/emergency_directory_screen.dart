import 'package:flutter/material.dart';
import '../../../core/services/autonomous_sos_engine.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/resqmate_3d.dart';
import '../data/emergency_numbers.dart';

class EmergencyDirectoryScreen extends StatefulWidget {
  const EmergencyDirectoryScreen({super.key});

  @override
  State<EmergencyDirectoryScreen> createState() => _EmergencyDirectoryScreenState();
}

class _EmergencyDirectoryScreenState extends State<EmergencyDirectoryScreen> {
  String _query = '';
  String _selectedCat = 'All';

  @override
  Widget build(BuildContext context) {
    final cats = ['All', 'National', 'Medical', 'Security', 'Fire & Rescue', 'Disaster', 'Utilities'];
    final filtered = kEmergencyDirectory.where((e) {
      final matchesCat = _selectedCat == 'All' || e.category == _selectedCat;
      final q = _query.trim().toLowerCase();
      final matchesQ = q.isEmpty ||
          e.name.toLowerCase().contains(q) ||
          e.number.contains(q) ||
          e.description.toLowerCase().contains(q);
      return matchesCat && matchesQ;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Numbers (Offline)')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Search 112, Police, Fire, Ambulance, ECG, NADMO...',
                prefixIcon: Icon(Icons.search_rounded, color: AppColors.navy),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: cats.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = cats[i];
                final active = _selectedCat == c;
                return ChoiceChip(
                  label: Text(
                    c,
                    style: TextStyle(
                      color: active ? Colors.white : AppColors.navy,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  selected: active,
                  selectedColor: AppColors.red,
                  backgroundColor: Colors.white,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _selectedCat = c),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, index) {
                final entry = filtered[index];
                return Tilt3DCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: entry.color.withValues(alpha: 0.13),
                            child: Icon(entry.icon, color: entry.color),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        entry.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.navy,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                    ),
                                    if (entry.tollFree)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.greenSoft,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Text(
                                          'TOLL-FREE',
                                          style: TextStyle(
                                            color: AppColors.green,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  entry.description,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: entry.color,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () =>
                                  AutonomousSosEngine.dialNumber(entry.number),
                              icon: const Icon(Icons.call_rounded, size: 18),
                              label: Text(
                                'Call ${entry.number}',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          if (entry.altNumber != null) ...[
                            const SizedBox(width: 8),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.navy,
                                side: const BorderSide(color: AppColors.cardBorder),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () => AutonomousSosEngine.dialNumber(
                                entry.altNumber!,
                              ),
                              child: Text(
                                entry.altNumber!,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ],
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
}

