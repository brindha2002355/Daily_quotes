import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:untitled/services/notification_service.dart';
import 'package:untitled/view/widgets/app_navigator.dart';
import 'package:untitled/view/widgets/appcolors.dart';
import 'package:untitled/view/widgets/privacy_bottomsheet.dart';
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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Key used to capture the shareable card as an image
  final GlobalKey _shareKey = GlobalKey();

  Map<String, String>? _content;
  bool _isLoading = true;
  BannerAd? _bannerAd;

  static const String _appLink =
      'https://play.google.com/store/apps/details?id=com.magwil.daily_quotes';

  // @override
  // void initState() {
  //   super.initState();
  //
  //   // ✅ Register callback FIRST before any async work
  //   AppNavigator.onShowContent = ({required String type, required int index}) {
  //     if (mounted) {
  //       _loadContent(type, index);
  //     }
  //   };
  //
  //   // ✅ Use addPostFrameCallback so the widget tree is ready
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     final args = ModalRoute.of(context)?.settings.arguments;
  //     if (args is Map && (args['type'] as String?)?.isNotEmpty == true) {
  //       _loadContent(args['type'] as String, args['index'] as int);
  //     } else if (widget.notifType.isNotEmpty) {
  //       _loadContent(widget.notifType, widget.notifIndex);
  //     } else {
  //       _loadTodayContent();
  //     }
  //
  //     _loadBannerAd();
  //   });
  // }
  @override
  void initState() {
    super.initState();

    // ✅ Register live callback immediately
    AppNavigator.onShowContent = ({required String type, required int index}) {
      if (mounted) _loadContent(type, index);
    };

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      // ✅ Check pending payload from notification tap FIRST
      bool handled = false;

      AppNavigator.drainPending((type, index) {
        handled = true;
        _loadContent(type, index);
      });

      if (handled) {
        _loadBannerAd();
        return;
      }

      // ✅ Then check route arguments (pushNamedAndRemoveUntil with args)
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map && (args['type'] as String?)?.isNotEmpty == true) {
        _loadContent(args['type'] as String, args['index'] as int);
        _loadBannerAd();
        return;
      }

      // ✅ Then widget props (cold start via main.dart)
      if (widget.notifType.isNotEmpty) {
        _loadContent(widget.notifType, widget.notifIndex);
        _loadBannerAd();
        return;
      }

      // ✅ Default: show today's content
      _loadTodayContent();
      _loadBannerAd();
    });
  }


  void _loadBannerAd() {
    _bannerAd = BannerAd(
      size: AdSize.banner,
      adUnitId: 'ca-app-pub-9096495587478274/6901937966',
      listener: BannerAdListener(
        onAdLoaded: (_) {
          debugPrint('✅ Banner ad loaded');
          if (mounted) setState(() {}); // ✅ triggers rebuild to show ad
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('❌ Banner ad failed: ${error.message}');
          ad.dispose();
          if (mounted) setState(() => _bannerAd = null);
        },
      ),
      request: const AdRequest(),
    )..load();
  }



  @override
  void dispose() {
    AppNavigator.onShowContent = null;
    _bannerAd?.dispose();
    super.dispose();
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

  void _loadTodayContent() {
    try {
      const userId = 'local_user';

      // ✅ Opened from notification tap — show that exact content
      if (widget.notifType.isNotEmpty) {
        _loadContent(widget.notifType, widget.notifIndex);
        return;
      }

      final state = NotificationService.getCurrentState(userId);

      if (state == null) {
        // First ever launch
        NotificationService.scheduleForUser(userId).then((_) {
          if (!mounted) return;
          final content = NotificationService.getTodayContent(userId);
          setState(() {
            _content = content;
            _isLoading = false;
          });
        });
        return;
      }

      // ✅ Same content all day — changes next day automatically
      final content = NotificationService.getTodayContent(userId);
      setState(() {
        _content = content;
        _isLoading = false;
      });

      // Schedule in background
      NotificationService.scheduleForUser(userId);

    } catch (e) {
      debugPrint('❌ _loadTodayContent: $e');
      setState(() => _isLoading = false);
    }
  }

  String _typeFromContentType(String contentType) {
    switch (contentType) {
      case 'quotes':
        return 'quote';
      case 'verse_ta':
        return 'verse_ta';
      default:
        return 'verse_en';
    }
  }

  void _loadContent(String type, int index) {
    final content = NotificationService.getContentForDisplay(type, index);
    setState(() {
      _content = content;
      _isLoading = false;
    });
  }

  // ── CONTENT LABEL HELPER ───────────────────────────────────────

  String _contentLabel() {
    final title = _content?['title'] ?? '';
    if (title.contains('📖')) return "TODAY'S VERSE";
    return "TODAY'S QUOTE";
  }

  Future<void> _shareAsImage() async {
    // ✅ No content? Do nothing.
    if (_content == null) return;

    try {
      final boundary = _shareKey.currentContext?.findRenderObject()
      as RenderRepaintBoundary?;
      if (boundary == null) return;

      // 3.0 pixel ratio = crisp on high-DPI screens
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData =
      await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final bytes = byteData.buffer.asUint8List();
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/daily_quote.png');
      await file.writeAsBytes(bytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'Daily Soup Quotes',
      );
    } catch (e) {
      debugPrint('❌ _shareAsImage: $e');
    }
  }

  Future<void> _shareAppLink() async {
    await Share.share(
      '✝️ Start your day with God\'s word! Download Daily Soup Quotes:\n$_appLink',
      subject: 'Daily Soup Quotes App',
    );
  }

  Future<void> _rateUs() async {
    final uri = Uri.parse(_appLink);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _openPrivacyPolicy() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LegalBottomSheet(isPrivacy: true),
    );
  }

  void _showShareSheet() {
    if (_content == null) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF00087E),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(color: AppColors.divider),
            ),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,  // ← wraps content height
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Share',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Georgia',
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Spread the word of God',
                  style: TextStyle(color: AppColors.goldLight, fontSize: 12),
                ),
                const SizedBox(height: 24),
                _ShareOption(
                  icon: Icons.image_outlined,
                  iconColor: AppColors.divider,
                  title: 'Share Verse as Image',
                  subtitle: 'Send today\'s content as a photo — WhatsApp, Instagram & more',
                  onTap: () {
                    Navigator.pop(context);
                    _shareAsImage();
                  },
                ),
                const SizedBox(height: 12),
                _ShareOption(
                  icon: Icons.share_outlined,
                  iconColor: AppColors.divider,
                  title: 'Share App Link',
                  subtitle: 'Invite friends to download Daily Soup Quotes:',
                  onTap: () {
                    Navigator.pop(context);
                    _shareAppLink();
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showShareAppSheet() {
    Navigator.pop(context); // close drawer first
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: const Color(0xFF00087E),
          borderRadius:
          const BorderRadius.vertical(top: Radius.circular(24)),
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
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 20),
            Text(
              'Share App',
              style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Georgia'),
            ),
            const SizedBox(height: 6),
            const Text(
              'Spread the word of God',
              style:
              TextStyle(color: AppColors.gold, fontSize: 12),
            ),
            const SizedBox(height: 24),
            _ShareOption(
              icon: Icons.share_outlined,
              iconColor: AppColors.gold,
              title: 'Share App Link',
              subtitle: 'Invite friends to download Daily Soup Quotes:',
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
      bottomNavigationBar: _bannerAd == null
          ? const SizedBox.shrink()
          : SizedBox(
        width: _bannerAd!.size.width.toDouble(),
        height: _bannerAd!.size.height.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      ),
      body: Column(
        children: [
          // ── Fixed top bar ──────────────────────────────────────
          Container(
            color: const Color(0xFF00087E),
            child: SafeArea(
              bottom: false,
              child: _buildTopBar(),
            ),
          ),

          // ── Scrollable body ────────────────────────────────────
          Expanded(
            child: Container(
              decoration: BoxDecoration(gradient: AppGradients.background),
              child: _isLoading
                  ? const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.gold))
                  : _content != null
                  ? _buildContentCard(_content!)
                  : _buildEmptyCard(),
            ),
          ),
        ],
      ),
    );
  }

  //── TOP BAR ────────────────────────────────────────────────────

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            child:
            const Icon(Icons.menu, color: AppColors.gold, size: 28),
          ),
          // ✅ Share icon — opens sheet only if content exists
          GestureDetector(
            onTap: _showShareSheet,
            child: const Icon(Icons.share,
                color: AppColors.gold, size: 26),
          ),
        ],
      ),
    );
  }



  Widget _buildContentCard(Map<String, String> content) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // Date
            Text(
              _formattedDate(),
              style: const TextStyle(
                color: Color(0xFF1A1A3E),
                fontSize: 13,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 24),



            Center(
              child: Text(
                _contentLabel(),
                style: const TextStyle(
                  color: AppColors.divider,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  fontFamily: 'Georgia',
                ),
              ),
            ),

            const SizedBox(height: 18),


            RepaintBoundary(
              key: _shareKey,
              child: _buildShareableCard(content),
            ),

            const SizedBox(height: 40),

            Center(
              child: Text(
                'Have a Great Day!',
                style: const TextStyle(
                  color: AppColors.divider,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Georgia',
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }



  Widget _buildShareableCard(Map<String, String> content) {

    final fullText = content['full'] ?? '';
    final reference = content['reference'] ?? '';  // e.g. "John 3:16"
    final book   = content['book'] ?? '';
    final chapter = content['chapter'] ?? '';
    final verse  = content['verse'] ?? '';
    final displayRef = (book.isNotEmpty && chapter.isNotEmpty && verse.isNotEmpty)
        ? '$book $chapter:$verse'
        : reference;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF00087E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Center(
          //   child: Container(
          //     padding:
          //     const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          //     decoration: BoxDecoration(
          //       border: Border.all(color: AppColors.divider, width: 1.5),
          //       borderRadius: BorderRadius.circular(6),
          //     ),
          //     child: Text(
          //       _contentLabel(),
          //       style: const TextStyle(
          //         color: AppColors.divider,
          //         fontSize: 13,
          //         fontWeight: FontWeight.w700,
          //         letterSpacing: 1.5,
          //       ),
          //     ),
          //   ),
          // ),
          const SizedBox(height: 20),


          Stack(
            children: [

              Text(
                fullText,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  height: 1.7,
                  foreground: Paint()
                    ..style = PaintingStyle.stroke
                    ..strokeWidth = 2
                    ..color = AppColors.divider,
                ),
              ),
              // Fill layer
              Text(
                fullText,
                style: const TextStyle(
                  color: AppColors.goldLight,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  height: 1.7,
                ),
              ),
            ],
          ),


          if (displayRef.isNotEmpty && (content['book']?.isNotEmpty == true)) ...[
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.gold.withOpacity(0.4)),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '📖 $displayRef',
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ],



      ),
    );
  }



  String _formattedDate() {
    final now = DateTime.now();
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday'
    ];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  Widget _buildEmptyCard() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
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
        decoration: const BoxDecoration(color: Color(0xFF00087E)),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // App header
              Container(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gold.withOpacity(0.3),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/app_icon.png',
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Daily Soup Quotes',
                      style: TextStyle(
                          color: AppColors.gold,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Georgia'),
                    ),
                  ],
                ),
              ),

              const Divider(color: AppColors.divider, height: 1),
              const SizedBox(height: 8),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Text(
                  'Menu',
                  style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 15,
                      fontWeight: FontWeight.w700),
                ),
              ),

              _DrawerItem(
                icon: Icons.settings,
                label: 'Settings',
                subtitle: '',
                iconColor: AppColors.gold,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/settings');
                },
              ),

              const SizedBox(height: 8),
              const Divider(color: AppColors.divider, height: 1),
              const SizedBox(height: 8),

              _DrawerItem(
                icon: Icons.star_outline_rounded,
                label: 'Rate Us',
                subtitle: '',
                iconColor: AppColors.gold,
                onTap: () {
                  Navigator.pop(context);
                  _rateUs();
                },
              ),
              _DrawerItem(
                icon: Icons.share_outlined,
                label: 'Share App',
                subtitle: '',
                iconColor: AppColors.gold,
                onTap: _showShareAppSheet,
              ),
              _DrawerItem(
                icon: Icons.shield_outlined,
                label: 'Privacy Policy',
                subtitle: '',
                iconColor: AppColors.gold,
                onTap: () {
                  Navigator.pop(context);
                  _openPrivacyPolicy();
                },
              ),

              const Spacer(),


            ],
          ),
        ),
      ),
    );
  }
}


class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color iconColor;
  final Color? labelColor;
  final Widget? trailing;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.iconColor,
    required this.onTap,
    this.labelColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        child: Container(
          padding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                      color: labelColor ?? AppColors.gold,
                      fontSize: 15,
                      fontWeight: FontWeight.w600),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}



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
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:AppColors.divider,),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        color: AppColors.divider,
                        fontSize: 14,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 12),
                  ),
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