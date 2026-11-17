import 'package:flutter/material.dart';
import '../services/campus_data_service.dart';
import '../theme/app_theme.dart';

class OfflineMapScreen extends StatefulWidget {
  final CampusDataService dataService;

  const OfflineMapScreen({
    super.key,
    required this.dataService,
  });

  @override
  State<OfflineMapScreen> createState() => _OfflineMapScreenState();
}

class _OfflineMapScreenState extends State<OfflineMapScreen> {
  bool _autoUpdateWifi = true;
  bool _isCheckingUpdate = false;
  String _lastUpdated = 'Oct 14, 2026';

  void _checkForUpdates() async {
    setState(() => _isCheckingUpdate = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _isCheckingUpdate = false;
        _lastUpdated = 'Just now';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('DDU Campus map pack is up to date!'),
          backgroundColor: AppTheme.emeraldGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.dataService,
      builder: (context, _) {
        final isDark = widget.dataService.isDarkMode;
        final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
        final borderColor = isDark ? const Color(0xFF334155) : AppTheme.borderSlate;
        final textPrimary = isDark ? const Color(0xFFF8FAFC) : AppTheme.textPrimary;
        final textSecondary = isDark ? const Color(0xFF94A3B8) : Colors.grey.shade600;
        final primaryAccent = isDark ? const Color(0xFF53B1FD) : AppTheme.primaryBlue;

        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF0F172A) : AppTheme.backgroundSlate,
          appBar: AppBar(
            backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
            foregroundColor: textPrimary,
            title: const Text('Offline Campus Map'),
            centerTitle: false,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: borderColor),
                    boxShadow: const [AppTheme.cardShadow],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.emeraldGreen.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle, size: 14, color: AppTheme.emeraldGreen),
                                SizedBox(width: 6),
                                Text(
                                  'READY FOR OFFLINE USE',
                                  style: TextStyle(
                                    color: AppTheme.emeraldGreen,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '42.8 MB',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: primaryAccent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'DDU Main Campus Pack',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Complete high-resolution vector geometry, 3D building envelopes, walkways, and full room search index.',
                        style: TextStyle(
                          fontSize: 13,
                          color: textSecondary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Divider(color: borderColor, height: 1),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Last updated: $_lastUpdated',
                            style: TextStyle(
                              fontSize: 12,
                              color: textSecondary,
                            ),
                          ),
                          _isCheckingUpdate
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : TextButton.icon(
                                  style: TextButton.styleFrom(
                                    foregroundColor: primaryAccent,
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: _checkForUpdates,
                                  icon: const Icon(Icons.refresh, size: 16),
                                  label: const Text('Check Update', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Storage breakdown
                Text(
                  'STORAGE BREAKDOWN',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                    boxShadow: const [AppTheme.cardShadow],
                  ),
                  child: Column(
                    children: [
                      // Progress segments
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 242,
                              child: Container(height: 10, color: primaryAccent),
                            ),
                            Expanded(
                              flex: 121,
                              child: Container(height: 10, color: AppTheme.tealSecondary),
                            ),
                            Expanded(
                              flex: 65,
                              child: Container(height: 10, color: Colors.amber.shade600),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildStorageItem(
                        color: primaryAccent,
                        title: 'Vector Map Geometry & Walkways',
                        size: '24.2 MB',
                        textPrimary: textPrimary,
                      ),
                      Divider(color: borderColor, height: 16),
                      _buildStorageItem(
                        color: AppTheme.tealSecondary,
                        title: 'Building 3D Heights & Campus Assets',
                        size: '12.1 MB',
                        textPrimary: textPrimary,
                      ),
                      Divider(color: borderColor, height: 16),
                      _buildStorageItem(
                        color: Colors.amber.shade600,
                        title: 'Offline Search Directory & Plaque Codes',
                        size: '6.5 MB',
                        textPrimary: textPrimary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Offline capabilities
                Text(
                  'OFFLINE CAPABILITIES',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                    boxShadow: const [AppTheme.cardShadow],
                  ),
                  child: Column(
                    children: [
                      _buildFeatureRow(
                        icon: Icons.explore_rounded,
                        title: 'Turn-by-Turn Walk Navigation',
                        description: 'Full shortest-path algorithm runs locally on device without cellular data.',
                        primaryAccent: primaryAccent,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                      Divider(color: borderColor, height: 20),
                      _buildFeatureRow(
                        icon: Icons.search_rounded,
                        title: 'Instant Search & Directory',
                        description: 'Search all 150+ classrooms, labs, offices, and faculties offline.',
                        primaryAccent: primaryAccent,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                      Divider(color: borderColor, height: 20),
                      _buildFeatureRow(
                        icon: Icons.qr_code_scanner_rounded,
                        title: 'QR Plaque Indoor Locator',
                        description: 'Instant door plaque recognition without pinging an external server.',
                        primaryAccent: primaryAccent,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Settings toggle
                Material(
                  color: cardBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: borderColor),
                  ),
                  child: SwitchListTile(
                    value: _autoUpdateWifi,
                    activeColor: primaryAccent,
                    title: Text(
                      'Auto-Update over Campus Wi-Fi',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: textPrimary),
                    ),
                    subtitle: Text(
                      'Silently download campus building changes and updates when connected to eduroam or DDU-Student Wi-Fi.',
                      style: TextStyle(fontSize: 12, color: textSecondary),
                    ),
                    onChanged: (val) {
                      setState(() => _autoUpdateWifi = val);
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStorageItem({
    required Color color,
    required String title,
    required String size,
    required Color textPrimary,
  }) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
        ),
        Text(
          size,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureRow({
    required IconData icon,
    required String title,
    required String description,
    required Color primaryAccent,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: primaryAccent.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: primaryAccent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: textSecondary,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
