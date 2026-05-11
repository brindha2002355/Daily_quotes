import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:untitled/provider/auth_provider.dart';
import 'package:untitled/services/notification_service.dart';
import 'package:untitled/view/widgets/appcolors.dart';
import 'package:untitled/view/widgets/starpainter.dart';
import 'package:untitled/view/widgets/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  final String notifType;
  final int notifIndex;

  const HomeScreen({
    super.key,
    this.notifType = '',
    this.notifIndex = 0,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Offset> _stars = generateStars(40);
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Map<String, String>? _content; // Today's / notification content
  bool _isLoading = true;

  static const String _appLink =
      'https://play.google.com/store/apps/details?id=com.youapp';

  // ── INIT ───────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    if (widget.notifType.isNotEmpty) {
      _loadContent(widget.notifType, widget.notifIndex);
    } else {
      _loadTodayContent();
    }
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.notifType.isNotEmpty &&
        (widget.notifType != oldWidget.notifType ||
            widget.notifIndex != oldWidget.notifIndex)) {
      _loadContent(widget.notifType, widget.notifIndex);
    }
  }

  // ── LOAD TODAY'S CONTENT (app direct open) ─────────────────────
  void _loadTodayContent() {
    try {
      final box = Hive.box(AuthProvider.boxName);
      final userId = box.get(AuthProvider.keyUserId, defaultValue: '');
      if (userId.isEmpty) {
        setState(() => _isLoading = false);
        return;
      }

      final state = NotificationService.getCurrentState(userId);
      if (state == null) {
        setState(() => _isLoading = false);
        return;
      }

      final type = NotificationService.getCurrentType(state);
      final index = NotificationService.getCurrentIndex(state, type);
      _loadContent(type, index);
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  // ── LOAD CONTENT BY TYPE + INDEX ───────────────────────────────
  void _loadContent(String type, int index) {
    final content = NotificationService.getContentForDisplay(type, index);
    setState(() {
      _content = content;
      _isLoading = false;
    });
  }

  // ── SHARE — today's/notification content ───────────────────────
  void _shareToWhatsApp() async {
    final text = _content?['full'] ?? '';
    if (text.isEmpty) return;
    final encoded = Uri.encodeComponent(text);
    final uri = Uri.parse('whatsapp://send?text=$encoded');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      await Share.share(text, subject: 'Daily Blessing');
    }
  }

  void _shareGeneral() async {
    final text = _content?['full'] ?? '';
    if (text.isEmpty) return;
    await Share.share(text, subject: 'Daily Blessing');
  }

  // ── SHARE APP LINK ─────────────────────────────────────────────
  void _shareAppLink() async {
    await Share.share(
      '✝️ Start your day with God\'s word! Download Daily Blessings:\n$_appLink',
      subject: 'Daily Blessings App',
    );
  }

  void _rateUs() async {
    final uri = Uri.parse(_appLink);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _openPrivacyPolicy() async {
    final uri = Uri.parse('https://yourwebsite.com/privacy-policy');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  // ── LOGOUT ─────────────────────────────────────────────────────
  void _confirmLogout() {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1030),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout',
            style: TextStyle(color: Colors.white, fontFamily: 'Georgia')),
        content: const Text('Are you sure you want to logout?',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
            const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final auth = context.read<AuthProvider>();
              await auth.clearSession();
              if (!mounted) return;
              Navigator.pushReplacementNamed(context, '/login');
            },
            child: const Text('Logout',
                style: TextStyle(color: Color(0xFFE05C5C))),
          ),
        ],
      ),
    );
  }

  // ── DELETE ACCOUNT ─────────────────────────────────────────────
  void _confirmBlockAccount() {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1030),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Account',
            style: TextStyle(color: Color(0xFFE05C5C), fontFamily: 'Georgia')),
        content: const Text(
            'This will permanently delete your account and all data. This action cannot be undone.',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
            const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              if (!mounted) return;
              Navigator.pushReplacementNamed(context, '/login');
            },
            child: const Text('Delete Account',
                style: TextStyle(color: Color(0xFFE05C5C))),
          ),
        ],
      ),
    );
  }

  // ── SHARE APP BOTTOM SHEET ─────────────────────────────────────
  void _showShareAppSheet() {
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A0A2E),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: AppColors.divider),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 20),
            ShaderMask(
              shaderCallback: (b) => AppGradients.gold.createShader(b),
              child: const Text('Share',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Georgia')),
            ),
            const SizedBox(height: 6),
            const Text('Spread the word of God',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            const SizedBox(height: 24),

            // Share today's content to WhatsApp
            _ShareOption(
              icon: Icons.chat_bubble_outline,
              iconColor: const Color(0xFF25D366),
              title: 'Share Quote on WhatsApp',
              subtitle: 'Send today\'s content directly to WhatsApp',
              onTap: () {
                Navigator.pop(context);
                _shareToWhatsApp();
              },
            ),
            const SizedBox(height: 12),

            // Share app link
            _ShareOption(
              icon: Icons.share_outlined,
              iconColor: AppColors.gold,
              title: 'Share App Link',
              subtitle: 'Invite friends to download Daily Blessings',
              onTap: () {
                Navigator.pop(context);
                _shareAppLink();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ── BUILD ──────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(),
      body: Container(
        decoration: BoxDecoration(gradient: AppGradients.background),
        child: Stack(
          children: [
            CustomPaint(
                painter: StarsPainter(_stars), child: const SizedBox.expand()),
            SafeArea(
              child: Column(
                children: [
                  _buildTopBar(),
                  Expanded(
                    child: _isLoading
                        ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.gold,
                      ),
                    )
                        : SingleChildScrollView(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          // Always show today's/notification content
                          if (_content != null)
                            _buildContentCard(_content!)
                          else
                            _buildEmptyCard(),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── CONTENT CARD (notification + today's — same card) ──────────
  Widget _buildContentCard(Map<String, String> content) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppGradients.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Badge (reference) ───────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.gold.withOpacity(0.3), width: 1),
            ),
            child: Text(
              (content['reference'] ?? 'TODAY\'S BLESSING').toUpperCase(),
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ),

          // ── Section (quote section name போன்றவை) ───────────────
          if ((content['section'] ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              content['section']!,
              style:
              TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
            ),
          ],

          const SizedBox(height: 16),

          // ── Full Content Text ───────────────────────────────────
          Text(
            content['full'] ?? '',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontStyle: FontStyle.italic,
              height: 1.7,
              fontFamily: 'Georgia',
            ),
          ),

          const SizedBox(height: 20),

          // ── Share Buttons ───────────────────────────────────────
          Row(
            children: [
              // WhatsApp
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _shareToWhatsApp,
                  icon: const Icon(Icons.chat_bubble_outline,
                      color: Color(0xFF25D366), size: 16),
                  label: const Text('WhatsApp',
                      style:
                      TextStyle(color: Color(0xFF25D366), fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF25D366)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // General Share
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _shareGeneral,
                  icon: const Icon(Icons.share_outlined,
                      color: AppColors.gold, size: 16),
                  label: const Text('Share',
                      style:
                      TextStyle(color: AppColors.gold, fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.gold),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── EMPTY STATE (content load ஆகலன்னா) ────────────────────────
  Widget _buildEmptyCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppGradients.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider, width: 1),
      ),
      child: const Center(
        child: Text(
          'No content available.\nPlease check notification settings.',
          textAlign: TextAlign.center,
          style: TextStyle(
              color: AppColors.textMuted, fontSize: 14, height: 1.6),
        ),
      ),
    );
  }

  // ── DRAWER ─────────────────────────────────────────────────────
  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A0A2E), Color(0xFF0D0620)],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                decoration: BoxDecoration(
                    border: Border(
                        bottom:
                        BorderSide(color: AppColors.divider, width: 1))),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppGradients.gold),
                      child: const Icon(Icons.person,
                          color: Color(0xFF1A0A2E), size: 26),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShaderMask(
                          shaderCallback: (b) =>
                              AppGradients.gold.createShader(b),
                          child: const Text('Daily Blessings',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Georgia')),
                        ),
                        const Text('Walk with God every day',
                            style: TextStyle(
                                color: AppColors.textMuted, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _DrawerItem(
                icon: Icons.star_outline_rounded,
                label: 'Rate Us',
                subtitle: 'Love the app? Give us 5 stars',
                iconColor: const Color(0xFFFFD700),
                onTap: () {
                  Navigator.pop(context);
                  _rateUs();
                },
              ),
              _DrawerItem(
                icon: Icons.share_outlined,
                label: 'Share App',
                subtitle: 'Share quote or invite friends',
                iconColor: AppColors.gold,
                onTap: _showShareAppSheet,
              ),
              _DrawerItem(
                icon: Icons.shield_outlined,
                label: 'Privacy Policy',
                subtitle: 'How we handle your data',
                iconColor: const Color(0xFF7C9EF8),
                onTap: () {
                  Navigator.pop(context);
                  _openPrivacyPolicy();
                },
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Divider(color: AppColors.divider),
              ),
              _DrawerItem(
                icon: Icons.logout_rounded,
                label: 'Logout',
                subtitle: 'Sign out of your account',
                iconColor: const Color(0xFFE05C5C),
                labelColor: const Color(0xFFE05C5C),
                onTap: _confirmLogout,
              ),
              _DrawerItem(
                icon: Icons.block_rounded,
                label: 'Delete Account',
                subtitle: 'Permanently remove your account',
                iconColor: const Color(0xFFE05C5C),
                labelColor: const Color(0xFFE05C5C),
                onTap: _confirmBlockAccount,
              ),

            ],
          ),
        ),
      ),
    );
  }

  // ── TOP BAR ────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ShaderMask(
            shaderCallback: (bounds) => AppGradients.gold.createShader(bounds),
            child: const Text('Daily Blessings',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Georgia',
                    letterSpacing: 1)),
          ),
          Row(
            children: [
              _topBarIcon(Icons.notifications_outlined),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _scaffoldKey.currentState?.openDrawer(),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.divider)),
                  child:
                  const Icon(Icons.menu, color: AppColors.gold, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _topBarIcon(IconData icon) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surface,
          border: Border.all(color: AppColors.divider)),
      child: Icon(icon, color: AppColors.gold, size: 20),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// DRAWER ITEM
// ═══════════════════════════════════════════════════════════════════

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color iconColor;
  final Color? labelColor;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.iconColor,
    required this.onTap,
    this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration:
          BoxDecoration(borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: iconColor.withOpacity(0.12)),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: TextStyle(
                            color: labelColor ?? AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                    Text(subtitle,
                        style: const TextStyle(
                            color: AppColors.textMuted, fontSize: 11)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right,
                  color: AppColors.textMuted.withOpacity(0.5), size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// SHARE OPTION
// ═══════════════════════════════════════════════════════════════════

class _ShareOption extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ShareOption({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider)),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: iconColor.withOpacity(0.15)),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                color: AppColors.textMuted, size: 14),
          ],
        ),
      ),
    );
  }
}