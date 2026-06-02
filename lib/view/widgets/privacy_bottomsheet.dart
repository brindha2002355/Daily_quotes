import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:untitled/view/widgets/appcolors.dart';
import 'package:untitled/view/widgets/widgets.dart';

class LegalBottomSheet extends StatefulWidget {
  final bool isPrivacy;
  const LegalBottomSheet({super.key, required this.isPrivacy});

  @override
  State<LegalBottomSheet> createState() => _LegalBottomSheetState();
}

class _LegalBottomSheetState extends State<LegalBottomSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.isPrivacy ? 0 : 1, // ✅ Open correct tab
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.65,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration:  BoxDecoration(
            color:AppColors.surfaceLight,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),


              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              const SizedBox(height: 16),

              // ── Header Row ───────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    const Icon(
                      Icons.gavel_rounded,
                      color: AppColors.divider,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Privacy and Policy',
                        style: TextStyle(
                          color: AppColors.divider,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Georgia',
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.close,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // ── Tab Bar ──────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                 // height: 44,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                     color: AppColors.divider,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: AppColors.surfaceLight,
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.textMuted,
                    labelStyle: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                    tabs: const [
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shield_outlined, size: 15),
                            SizedBox(width: 6),
                            Text('Privacy Policy'),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.description_outlined, size: 15),
                            SizedBox(width: 6),
                            Text('Terms'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 4),

              // ── Black Divider ────────────────────
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Divider(
                  color: Colors.black,
                  thickness: 1.5,
                ),
              ),

              // ── Tab Content ──────────────────────
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab 1 — Privacy Policy
                    SingleChildScrollView(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                      child: _buildPrivacy(),
                    ),
                    // Tab 2 — Terms of Service
                    SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                      child: _buildTerms(),
                    ),
                  ],
                ),
              ),

              // ── I UNDERSTAND Button ───────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                child: GoldButton(
                  label: 'I UNDERSTAND',
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Privacy Policy ────────────────────────────────────────────
  Widget _buildPrivacy() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _meta('March 26, 2026'),
        _intro(
          'This Privacy Policy describes how we collect, use, and share '
              'your information when you use our mobile application.',
        ),
        _section(
          Icons.info_outline,
          'Information We Collect Automatically',
          'When you use the App, certain information is collected automatically '
              'via Google Firebase and Google Analytics for Firebase to help us '
              'understand how the App is being used and to improve its performance.',
        ),
        _section(
          Icons.tune,
          'How We Use Your Information',
          'We use the collected data for the following Legitimate Interests '
              '(under GDPR): to provide and maintain the App\'s functionality, '
              'to analyze App performance and fix bugs/crashes, and to improve '
              'the user experience based on popular content.',
        ),
        _section(
          Icons.share_outlined,
          'Third-Party Service Providers',
          'We share data with Google Firebase as a Data Processor for '
              'database storage and analytics.',
        ),
        _section(
          Icons.verified_user_outlined,
          'Your Rights (GDPR & CCPA)',
          'Depending on your location, you have the right to access a copy '
              'of your data, the right to request deletion of your data, and the '
              'right to opt-out by uninstalling the App or adjusting your device\'s '
              'Ads or Privacy settings.',
        ),
        _section(
          Icons.access_time,
          'Data Retention',
          'Analytics data is retained for 14 months by default '
              '(Google Analytics 4). Authentication data is kept until '
              'you delete your account.',
        ),
        _section(
          Icons.child_care,
          'Children\'s Privacy',
          'Our App is not intended for children under 13 '
              '(or under 16 in the EU). We do not knowingly collect '
              'personal data from children.',
        ),
        _section(
          Icons.mail_outline,
          'Contact Us',
          'For any questions about this Privacy Policy, contact us at '
              'mail@magwilglobal.com.',
        ),
      ],
    );
  }

  // ── Terms of Service ──────────────────────────────────────────
  Widget _buildTerms() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _meta('March 26, 2026'),
        _intro(
          'By downloading or using this App, these terms will automatically '
              'apply to you. Please read them carefully before using the App.',
        ),
        _section(
          Icons.menu_book_outlined,
          'Use of Content',
          'All quotes and Bible verses are for personal, non-commercial use. '
              'You may share them using the built-in Share button.',
        ),
        _section(
          Icons.block,
          'Prohibited Activity',
          'You may not attempt to extract the source code of the App or '
              'translate the App into other languages without our permission.',
        ),
        _section(
          Icons.update,
          'Changes to the App',
          'We reserve the right to update or stop the App at any time '
              'without prior notice.',
        ),
        _section(
          Icons.warning_amber_outlined,
          'No Warranty',
          'The App is provided as-is without any warranty. We are not '
              'responsible for any technical issues or data loss.',
        ),
      ],
    );
  }

  // ── Helpers ───────────────────────────────────────────────────

  Widget _meta(String date) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      'Last updated: $date',
      style: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 11,
      ),
    ),
  );

  Widget _intro(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
        height: 1.6,
      ),
    ),
  );

  Widget _section(IconData icon, String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section Title with Icon ───────────
        Row(
          children: [
            Icon(icon, color: AppColors.divider, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: AppColors.divider,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // ── Section Body ──────────────────────
        Padding(
          padding: const EdgeInsets.only(left: 24),
          child: Text(
            body,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 12),
        // ── Black Divider ─────────────────────
        const Divider(
          color: Colors.black,
          thickness: 1,
        ),
      ],
    ),
  );
}