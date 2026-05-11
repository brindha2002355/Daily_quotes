import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import 'widgets/appcolors.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String userId = 'local_user';
  // settings_page.dart
  String _selectedLanguage = 'English';
  String _selectedContentType = 'Quotes';  // ✅ 'Bible Verses' → 'Quotes'
  bool _pushNotificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentSettings();
  }

  void _loadCurrentSettings() {
    final state = NotificationService.getCurrentState('local_user');
    if (state == null) return;
    setState(() {
      _pushNotificationsEnabled = state.notifEnabled;
      if (state.contentType == 'quotes') {
        _selectedContentType = 'Quotes';
      } else if (state.contentType == 'verse_ta') {
        _selectedContentType = 'Bible Verses';
        _selectedLanguage = 'Tamil';
      } else {
        _selectedContentType = 'Bible Verses';
        _selectedLanguage = 'English';
      }
    });
  }

  // ✅ Snackbar helper
  void _showSnackbar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.notifications_off_rounded
                  : Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor:
        isError ? Colors.red.shade700 : const Color(0xFF00087E),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isError
                ? Colors.red.shade300
                : AppColors.gold.withOpacity(0.4),
          ),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ✅ Update settings + show snackbar
  Future<void> updateNotificationSettings({
    required String contentType,
  }) async {
    await NotificationService.updateSettings(
      userId: 'local_user',
      enabled: _pushNotificationsEnabled,
      contentType: contentType,
    );

    if (!mounted) return;

    // Pick snackbar message based on what changed
    String message;
    if (!_pushNotificationsEnabled) {
      message = '🔕 Notifications disabled';
    } else if (contentType == 'quotes') {
      message = '✨ Quotes selected — starts tomorrow at 6AM';
    } else if (contentType == 'verse_en') {
      message = '📖 English Bible Verses — starts tomorrow at 6AM';
    } else if (contentType == 'verse_ta') {
      message = '📖 Tamil Bible Verses — starts tomorrow at 6AM';
    } else {
      message = '✅ Settings saved — starts tomorrow at 6AM';
    }

    _showSnackbar(message, isError: !_pushNotificationsEnabled);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF00087E),
      body: Column(
        children: [
          // ── Top Bar ──────────────────────────────────────────
          Container(
            color: const Color(0xFF00087E),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.maybePop(context),
                      child: const Icon(Icons.arrow_back,
                          color: AppColors.gold, size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Settings',
                      style: TextStyle(
                        color: AppColors.gold,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Georgia',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Body ─────────────────────────────────────────────
          Expanded(
            child: Container(
              decoration: BoxDecoration(gradient: AppGradients.background),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),

                    Text(
                      'GENERAL PREFERENCES',
                      style: TextStyle(
                        color: const Color(0xFF1A1A3E).withOpacity(0.6),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Customize how you experience Bible Verses & Quotes.',
                      style: TextStyle(
                        color: const Color(0xFF1A1A3E).withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ── Content Type ──────────────────────────
                    _SectionCard(
                      icon: Icons.menu_book_outlined,
                      title: 'Content Type',
                      child: Column(
                        children: [
                          _OptionTile(
                            label: 'Bible Verses',
                            isSelected:
                            _selectedContentType == 'Bible Verses',
                            onTap: () async {
                              setState(() =>
                              _selectedContentType = 'Bible Verses');
                              await updateNotificationSettings(
                                contentType: _selectedLanguage == 'Tamil'
                                    ? 'verse_ta'
                                    : 'verse_en',
                              );
                            },
                          ),
                          Divider(
                            color: AppColors.divider.withOpacity(0.2),
                            height: 1,
                            indent: 16,
                            endIndent: 16,
                          ),
                          _OptionTile(
                            label: 'Quotes',
                            isSelected: _selectedContentType == 'Quotes',
                            onTap: () async {
                              setState(
                                      () => _selectedContentType = 'Quotes');
                              await updateNotificationSettings(
                                  contentType: 'quotes');
                            },
                          ),
                        ],
                      ),
                    ),

                    // ── Language ──────────────────────────────
                    if (_selectedContentType == 'Bible Verses') ...[
                      const SizedBox(height: 16),
                      _SectionCard(
                        icon: Icons.translate,
                        title: 'Content Language',
                        child: Column(
                          children: [
                            Padding(
                              padding:
                              const EdgeInsets.fromLTRB(16, 12, 16, 4),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Select Language',
                                  style: TextStyle(
                                    color: const Color(0xFF1A1A3E)
                                        .withOpacity(0.5),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                            _OptionTile(
                              label: 'English',
                              isSelected: _selectedLanguage == 'English',
                              onTap: () async {
                                setState(
                                        () => _selectedLanguage = 'English');
                                await updateNotificationSettings(
                                    contentType: 'verse_en');
                              },
                            ),
                            Divider(
                              color: AppColors.divider.withOpacity(0.2),
                              height: 1,
                              indent: 16,
                              endIndent: 16,
                            ),
                            _OptionTile(
                              label: 'Tamil',
                              isSelected: _selectedLanguage == 'Tamil',
                              onTap: () async {
                                setState(() => _selectedLanguage = 'Tamil');
                                await updateNotificationSettings(
                                    contentType: 'verse_ta');
                              },
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // ── Notifications Toggle ──────────────────
                    _SectionCard(
                      icon: Icons.notifications_outlined,
                      title: 'Notifications',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Push Notifications',
                                    style: TextStyle(
                                      color: Color(0xFF1A1A3E),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Daily Quotes & Verses at 6AM',
                                    style: TextStyle(
                                      color: Color(0xFF444480),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            CupertinoSwitch(
                              value: _pushNotificationsEnabled,
                              activeColor: const Color(0xFF00087E),
                              onChanged: (val) async {
                                setState(() =>
                                _pushNotificationsEnabled = val);

                                final contentType =
                                _selectedContentType == 'Quotes'
                                    ? 'quotes'
                                    : (_selectedLanguage == 'Tamil'
                                    ? 'verse_ta'
                                    : 'verse_en');

                                await updateNotificationSettings(
                                  contentType: contentType,
                                );

                                // ✅ Toggle-க்கு separate snackbar
                                if (!mounted) return;
                                _showSnackbar(
                                  val
                                      ? '🔔 Notifications enabled — daily at 6AM'
                                      : '🔕 Notifications disabled',
                                  isError: !val,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    Center(
                      child: Text(
                        'Version 0.0.1',
                        style: TextStyle(
                          color: const Color(0xFF1A1A3E).withOpacity(0.3),
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── SECTION CARD ───────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.divider, size: 16),
            const SizedBox(width: 6),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF1A1A3E),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border:
            Border.all(color: AppColors.divider.withOpacity(0.3)),
          ),
          child: child,
        ),
      ],
    );
  }
}

// ── OPTION TILE ────────────────────────────────────────────────────

class _OptionTile extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF1A1A3E),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.gold : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? AppColors.gold
                      : const Color(0xFF1A1A3E).withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(
                Icons.check,
                size: 14,
                color: Color(0xFF00087E),
              )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}