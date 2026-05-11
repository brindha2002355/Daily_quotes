import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../provider/auth_provider.dart';
import '../services/notification_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

  String userId = '';

  String _selectedLanguage = 'English';
  String _selectedContentType = 'Bible Verses';
  bool _pushNotificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    loadUserId();
  }

  Future<void> loadUserId() async {

    final box = await Hive.openBox(
      AuthProvider.boxName,
    );

    userId = box.get(
      AuthProvider.keyUserId,
      defaultValue: '',
    );

    print("USER ID : $userId");

    setState(() {});
  }

  Future<void> updateNotificationSettings({
    required String contentType,
  }) async {

    if (userId.isEmpty) return;

    await NotificationService.updateSettings(
      userId: userId,
      enabled: _pushNotificationsEnabled,
      contentType: contentType,
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF12121F),

      appBar: AppBar(
        backgroundColor: const Color(0xFF12121F),
        elevation: 0,

        leading: const Icon(
          Icons.settings_outlined,
          color: Colors.white70,
          size: 20,
        ),

        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ================= HEADER =================

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),

              child: Row(
                children: [

                  GestureDetector(
                    onTap: () => Navigator.maybePop(context),

                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),

                  const SizedBox(width: 12),

                  const Text(
                    'Settings',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Spacer(),

                  Container(
                    width: 36,
                    height: 36,

                    decoration: BoxDecoration(
                      shape: BoxShape.circle,

                      border: Border.all(
                        color: const Color(0xFF7C5CBF),
                        width: 2,
                      ),

                      color: const Color(0xFF2A2A3E),
                    ),

                    child: const Icon(
                      Icons.person,
                      color: Colors.white70,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ================= GENERAL TEXT =================

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),

              child: Text(
                'GENERAL PREFERENCES',

                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),

              child: Text(
                'Customize how you experience Bible Verses & Quotes.',

                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 12,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ================= CONTENT TYPE =================

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),

              child: _SectionCard(
                icon: Icons.menu_book_outlined,
                title: 'Content Type',

                child: Column(
                  children: [

                    _LanguageOption(
                      language: 'Bible Verses',

                      isSelected:
                      _selectedContentType == 'Bible Verses',

                      onTap: () async {

                        setState(() {
                          _selectedContentType = 'Bible Verses';
                        });

                        await updateNotificationSettings(
                          contentType: _selectedLanguage == 'Tamil'
                              ? 'verse_ta'
                              : 'verse_en',
                        );
                      },
                    ),

                    Divider(
                      color: Colors.white.withOpacity(0.05),
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                    ),

                    _LanguageOption(
                      language: 'Quotes',

                      isSelected:
                      _selectedContentType == 'Quotes',

                      onTap: () async {

                        setState(() {
                          _selectedContentType = 'Quotes';
                        });

                        await updateNotificationSettings(
                          contentType: 'quotes',
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // ================= LANGUAGE =================

            if (_selectedContentType == 'Bible Verses') ...[

              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),

                child: _SectionCard(
                  icon: Icons.translate,
                  title: 'Content Language',

                  child: Column(
                    children: [

                      Padding(
                        padding:
                        const EdgeInsets.fromLTRB(16, 12, 16, 8),

                        child: Align(
                          alignment: Alignment.centerLeft,

                          child: Text(
                            'Select Language',

                            style: TextStyle(
                              color:
                              Colors.white.withOpacity(0.5),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),

                      // English

                      _LanguageOption(
                        language: 'English',

                        isSelected:
                        _selectedLanguage == 'English',

                        onTap: () async {

                          setState(() {
                            _selectedLanguage = 'English';
                          });

                          await updateNotificationSettings(
                            contentType: 'verse_en',
                          );
                        },
                      ),

                      Divider(
                        color: Colors.white.withOpacity(0.05),
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                      ),

                      // Tamil

                      _LanguageOption(
                        language: 'Tamil',

                        isSelected:
                        _selectedLanguage == 'Tamil',

                        onTap: () async {

                          setState(() {
                            _selectedLanguage = 'Tamil';
                          });

                          await updateNotificationSettings(
                            contentType: 'verse_ta',
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),

            // ================= NOTIFICATIONS =================

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),

              child: _SectionCard(
                icon: Icons.notifications_outlined,
                title: 'Notifications',

                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),

                  child: Row(
                    children: [

                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [

                            Text(
                              'Push Notifications',

                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),

                            SizedBox(height: 2),

                            Text(
                              'Daily Quotes & Verses',

                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      CupertinoSwitch(
                        value: _pushNotificationsEnabled,

                        onChanged: (val) async {

                          setState(() {
                            _pushNotificationsEnabled = val;
                          });

                          await updateNotificationSettings(
                            contentType:
                            _selectedContentType == 'Quotes'
                                ? 'quotes'
                                : (_selectedLanguage == 'Tamil'
                                ? 'verse_ta'
                                : 'verse_en'),
                          );
                        },

                        activeColor: const Color(0xFF7C5CBF),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ================= ACCOUNT =================

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),

              child: _SectionCard(
                icon: Icons.person_outline,
                title: 'Account',

                child: ListTile(

                  onTap: () {
                    // Logout action
                  },

                  leading: const Icon(
                    Icons.logout,
                    color: Color(0xFFE05C5C),
                    size: 20,
                  ),

                  title: const Text(
                    'Logout',

                    style: TextStyle(
                      color: Color(0xFFE05C5C),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  trailing: const Icon(
                    Icons.chevron_right,
                    color: Colors.white30,
                    size: 20,
                  ),

                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // ================= VERSION =================

            Center(
              child: Text(
                'App Version 2.4.0 (Build 892)',

                style: TextStyle(
                  color: Colors.white.withOpacity(0.25),
                  fontSize: 11,
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ================= SECTION CARD =================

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

            Icon(
              icon,
              color: const Color(0xFFFFB347),
              size: 16,
            ),

            const SizedBox(width: 6),

            Text(
              title,

              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Container(
          width: double.infinity,

          decoration: BoxDecoration(
            color: const Color(0xFF1E1E30),
            borderRadius: BorderRadius.circular(12),
          ),

          child: child,
        ),
      ],
    );
  }
}

// ================= OPTION TILE =================

class _LanguageOption extends StatelessWidget {

  final String language;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),

      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),

        child: Row(
          children: [

            Expanded(
              child: Text(
                language,

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,

              decoration: BoxDecoration(
                shape: BoxShape.circle,

                color: isSelected
                    ? const Color(0xFF7C5CBF)
                    : Colors.transparent,

                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF7C5CBF)
                      : Colors.white.withOpacity(0.3),
                  width: 2,
                ),
              ),

              child: isSelected
                  ? const Icon(
                Icons.check,
                size: 14,
                color: Colors.white,
              )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}