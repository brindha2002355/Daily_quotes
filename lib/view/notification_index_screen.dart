import 'package:flutter/material.dart';
import 'package:untitled/models/liked_item.dart';

import 'package:untitled/view/widgets/appcolors.dart';
import 'package:untitled/view/widgets/starpainter.dart';

class NotificationInboxScreen extends StatefulWidget {
  const NotificationInboxScreen({super.key});

  @override
  State<NotificationInboxScreen> createState() => _NotificationInboxScreenState();
}

class _NotificationInboxScreenState extends State<NotificationInboxScreen> {
  List<LikedItem> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() => _items = LikeService.getAllLiked());
  }

  String _timeAgo(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    final months = ['Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  String _timeOnly(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final min = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$min $ampm';
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'quote': return Icons.auto_awesome;
      case 'verse_en': return Icons.menu_book_outlined;
      case 'verse_ta': return Icons.menu_book_outlined;
      default: return Icons.star_outline;
    }
  }

  String _typeTitle(String type) {
    switch (type) {
      case 'quote': return "Today's Thought";
      case 'verse_en': return 'Daily Scripture';
      case 'verse_ta': return 'Daily Scripture';
      default: return 'Daily Blessing';
    }
  }

  @override
  Widget build(BuildContext context) {
    final stars = generateStars(30);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppGradients.background),
        child: Stack(
          children: [
            CustomPaint(painter: StarsPainter(stars), child: const SizedBox.expand()),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Top Bar ──────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Row(
                      children: [
                        const Icon(Icons.menu, color: AppColors.gold, size: 24),
                        const SizedBox(width: 12),
                        ShaderMask(
                          shaderCallback: (b) => AppGradients.gold.createShader(b),
                          child: const Text('Daily Blessings',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Georgia')),
                        ),
                        const Spacer(),
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.gold.withOpacity(0.5)),
                            color: AppColors.surface,
                          ),
                          child: const Icon(Icons.person, color: AppColors.gold, size: 20),
                        ),
                      ],
                    ),
                  ),

                  // ── Header ───────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('STAY CONNECTED',
                                style: TextStyle(
                                    color: AppColors.gold.withOpacity(0.7),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.5)),
                            const SizedBox(height: 4),
                            const Text('Notifications',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Georgia')),
                          ],
                        ),
                        const Spacer(),
                        if (_items.isNotEmpty)
                          GestureDetector(
                            onTap: () async {
                              await LikeService.clearAll();
                              _load();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.divider),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text('Clear All',
                                  style: TextStyle(
                                      color: AppColors.textMuted, fontSize: 12)),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // ── List ─────────────────────────────────────────
                  Expanded(
                    child: _items.isEmpty
                        ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.notifications_off_outlined,
                              color: AppColors.textMuted.withOpacity(0.3),
                              size: 56),
                          const SizedBox(height: 16),
                          const Text("You're all caught up for now.",
                              style: TextStyle(
                                  color: AppColors.textMuted, fontSize: 14)),
                        ],
                      ),
                    )
                        : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: _items.length,
                      itemBuilder: (_, i) => _buildNotifCard(_items[i], i == 0),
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

  Widget _buildNotifCard(LikedItem item, bool isLatest) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isLatest
            ? const Color(0xFF2A1A4E)
            : const Color(0xFF1A1035),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isLatest
              ? const Color(0xFF7C5CBF).withOpacity(0.5)
              : AppColors.divider,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header row ────────────────────────────────────────
            Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isLatest
                        ? AppColors.gold.withOpacity(0.15)
                        : AppColors.surface,
                  ),
                  child: Icon(_typeIcon(item.type),
                      color: isLatest ? AppColors.gold : AppColors.textMuted,
                      size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _typeTitle(item.type),
                    style: TextStyle(
                      color: isLatest ? Colors.white : AppColors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  isLatest ? _timeOnly(item.savedAt) : _timeAgo(item.savedAt),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 11,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // ── Content ───────────────────────────────────────────
            Text(
              '"${item.full}"',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isLatest
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontSize: 14,
                fontStyle: FontStyle.italic,
                height: 1.5,
                fontFamily: 'Georgia',
              ),
            ),

            const SizedBox(height: 10),

            // ── Reference ─────────────────────────────────────────
            Text(
              item.reference,
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}