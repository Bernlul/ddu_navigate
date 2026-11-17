import 'package:flutter/material.dart';
import '../services/campus_data_service.dart';
import '../theme/app_theme.dart';
import 'offline_map_screen.dart';

class ProfileScreen extends StatefulWidget {
  final CampusDataService dataService;

  const ProfileScreen({
    super.key,
    required this.dataService,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.dataService,
      builder: (context, _) {
        final isDark = widget.dataService.isDarkMode;
        final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
        final borderColor = isDark ? const Color(0xFF334155) : AppTheme.borderSlate;
        final textPrimary = isDark ? const Color(0xFFF8FAFC) : AppTheme.textPrimary;
        final textMuted = isDark ? const Color(0xFF94A3B8) : AppTheme.textMuted;

        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF0F172A) : AppTheme.backgroundSlate,
          appBar: AppBar(
            title: Text(
              'Student Profile & Settings',
              style: TextStyle(
                color: textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: false,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Student Profile Card
                _buildProfileCard(),
                const SizedBox(height: 20),

                // Language Selection
                _buildSectionHeader('Language / ቋንቋ / Afaan', textPrimary),
                _buildLanguageSelector(cardBg, borderColor, textPrimary, textMuted, isDark),
                const SizedBox(height: 20),

                // Map & Navigation Preferences
                _buildSectionHeader('Map & Navigation Preferences', textPrimary),
                _buildPreferencesCard(cardBg, borderColor, textPrimary, textMuted, isDark),
                const SizedBox(height: 20),

                // Offline Data
                _buildSectionHeader('Offline & Storage', textPrimary),
                _buildOfflineCard(context, cardBg, borderColor, textPrimary, textMuted),
                const SizedBox(height: 20),

                // Campus Emergency & Contacts
                _buildSectionHeader('Campus Safety & Support', textPrimary),
                _buildEmergencyCard(isDark),
                const SizedBox(height: 24),

                // App version
                Center(
                  child: Column(
                    children: [
                      Text(
                        'DDU Navigate v1.0.0 (Build 2026.10)',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? const Color(0xFF64748B) : Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Dire Dawa University ICT & Innovation Directorate',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? const Color(0xFF475569) : Colors.grey.shade400,
                        ),
                      ),
                    ],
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

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryBlue, Color(0xFF1E40AF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryBlue.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.2),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Center(
                  child: Text(
                    'BT',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bruk Tadesse',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Software Engineering • 3rd Year',
                      style: TextStyle(
                        color: Color(0xFFBFDBFE),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'ID: DDU/14022/14',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.tealSecondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Active',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Saved', '${widget.dataService.savedPlaces.length} places'),
              Container(width: 1, height: 24, color: Colors.white24),
              _buildStatItem('Campus', 'Main Campus'),
              Container(width: 1, height: 24, color: Colors.white24),
              _buildStatItem('Dorm', 'Block 04'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFBFDBFE),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 2),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: textColor,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(Color cardBg, Color borderColor, Color textPrimary, Color textMuted, bool isDark) {
    final languages = [
      {'code': 'en', 'name': 'English', 'native': 'English'},
      {'code': 'am', 'name': 'Amharic', 'native': 'አማርኛ'},
      {'code': 'om', 'name': 'Afaan Oromoo', 'native': 'Oromiffa'},
    ];

    final primaryAccent = isDark ? const Color(0xFF53B1FD) : AppTheme.primaryBlue;

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      child: Column(
        children: languages.asMap().entries.map((entry) {
          final index = entry.key;
          final lang = entry.value;
          final isSelected = widget.dataService.languageCode == lang['code'];

          return Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                title: Text(
                  lang['name']!,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? primaryAccent : textPrimary,
                  ),
                ),
                subtitle: Text(
                  lang['native']!,
                  style: TextStyle(
                    fontSize: 12,
                    color: isSelected ? AppTheme.tealSecondary : textMuted,
                  ),
                ),
                trailing: isSelected
                    ? Icon(Icons.check_circle_rounded, color: primaryAccent)
                    : null,
                onTap: () {
                  widget.dataService.setLanguage(lang['code']!);
                },
              ),
              if (index < languages.length - 1)
                Divider(height: 1, color: borderColor, indent: 16, endIndent: 16),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPreferencesCard(Color cardBg, Color borderColor, Color textPrimary, Color textMuted, bool isDark) {
    final primaryAccent = isDark ? const Color(0xFF53B1FD) : AppTheme.primaryBlue;

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      child: Column(
        children: [
          SwitchListTile(
            value: widget.dataService.show3DBuildings,
            activeColor: primaryAccent,
            title: Text('3D Campus Buildings', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: textPrimary)),
            subtitle: Text('Render realistic building heights on the campus canvas', style: TextStyle(fontSize: 12, color: textMuted)),
            secondary: Icon(Icons.apartment_rounded, color: primaryAccent),
            onChanged: (val) {
              widget.dataService.toggle3DBuildings(val);
            },
          ),
          Divider(height: 1, color: borderColor, indent: 56),
          SwitchListTile(
            value: widget.dataService.voiceGuidance,
            activeColor: primaryAccent,
            title: Text('Walking Voice Audio Guidance', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: textPrimary)),
            subtitle: Text('Speak upcoming campus walkway turns', style: TextStyle(fontSize: 12, color: textMuted)),
            secondary: const Icon(Icons.volume_up_outlined, color: AppTheme.tealSecondary),
            onChanged: (val) {
              widget.dataService.toggleVoiceGuidance(val);
            },
          ),
          Divider(height: 1, color: borderColor, indent: 56),
          SwitchListTile(
            value: widget.dataService.isDarkMode,
            activeColor: primaryAccent,
            title: Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: textPrimary)),
            subtitle: Text('Comfortable night-time navigation on campus', style: TextStyle(fontSize: 12, color: textMuted)),
            secondary: Icon(Icons.dark_mode_outlined, color: isDark ? const Color(0xFF53B1FD) : const Color(0xFF64748B)),
            onChanged: (val) {
              widget.dataService.toggleDarkMode(val);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(val ? 'Dark mode enabled' : 'Light mode enabled'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineCard(BuildContext context, Color cardBg, Color borderColor, Color textPrimary, Color textMuted) {
    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppTheme.emeraldGreen.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.cloud_done_rounded, color: AppTheme.emeraldGreen),
        ),
        title: Text(
          'Offline Campus Map',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: textPrimary),
        ),
        subtitle: Text(
          'Complete DDU Main Campus map (42.8 MB) is cached and ready without internet.',
          style: TextStyle(fontSize: 12, color: textMuted),
        ),
        trailing: Icon(Icons.chevron_right_rounded, color: textMuted),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OfflineMapScreen(dataService: widget.dataService),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmergencyCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2E1A1D) : Colors.red.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? const Color(0xFF7F1D1D) : Colors.red.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: isDark ? const Color(0xFFF87171) : Colors.red.shade700, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Campus Emergency Contacts',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isDark ? const Color(0xFFFCA5A5) : Colors.red.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildEmergencyRow('Campus Police & Security', '+251 25 111 0000', Icons.local_police_outlined, isDark),
          const SizedBox(height: 8),
          _buildEmergencyRow('DDU Health Clinic', '+251 25 111 0001', Icons.local_hospital_outlined, isDark),
          const SizedBox(height: 8),
          _buildEmergencyRow('ICT Helpdesk & Student Portal', '+251 25 111 0002', Icons.support_agent_outlined, isDark),
        ],
      ),
    );
  }

  Widget _buildEmergencyRow(String title, String phone, IconData icon, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Icon(icon, size: 16, color: isDark ? const Color(0xFFF87171) : Colors.red.shade800),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFFFCA5A5) : Colors.red.shade900,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Dialing $phone...')),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFFB91C1C) : Colors.red.shade700,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              phone,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
