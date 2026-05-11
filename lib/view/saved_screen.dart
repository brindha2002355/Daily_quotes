import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:untitled/models/liked_item.dart';

import 'package:untitled/view/widgets/appcolors.dart';
import 'package:untitled/view/widgets/starpainter.dart';
import 'package:url_launcher/url_launcher.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  List<LikedItem> _items = [];
  List<LikedItem> _filtered = [];
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'ALL SAVED';

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadItems();
  }

  void _loadItems() {
    setState(() {
      _items = LikeService.getAllLiked();
      _applyFilter();
    });
  }

  void _applyFilter() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filtered = _items.where((item) {
        final matchesSearch = query.isEmpty ||
            item.full.toLowerCase().contains(query) ||
            item.reference.toLowerCase().contains(query);
        final matchesFilter = _selectedFilter == 'ALL SAVED' ||
            item.type.toUpperCase().contains(_selectedFilter);
        return matchesSearch && matchesFilter;
      }).toList();
    });
  }

  String _formatDate(DateTime dt) {
    final months = ['Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'];
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final min = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}  $hour:$min $ampm';
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'quote': return 'MEDITATION';
      case 'verse_en': return 'SCRIPTURE';
      case 'verse_ta': return 'SCRIPTURE';
      default: return 'BLESSING';
    }
  }

  void _shareItem(LikedItem item) async {
    await Share.share(item.full, subject: 'Daily Blessing');
  }

  void _shareToWhatsApp(LikedItem item) async {
    final encoded = Uri.encodeComponent(item.full);
    final uri = Uri.parse('whatsapp://send?text=$encoded');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      await Share.share(item.full, subject: 'Daily Blessing');
    }
  }

  @override
  Widget build(BuildContext context) {
    final stars = generateStars(30);
    final filters = ['ALL SAVED', 'QUOTE', 'VERSE'];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppGradients.background),
        child: Stack(
          children: [
            CustomPaint(painter: StarsPainter(stars), child: const SizedBox.expand()),
            SafeArea(
              child: Column(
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

                  // ── Search Bar ───────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => _applyFilter(),
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Search saved verses...',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14),
                          prefixIcon: Icon(Icons.search, color: Colors.white.withOpacity(0.3), size: 20),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),

                  // ── Filter Chips ─────────────────────────────────
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filters.length,
                      itemBuilder: (_, i) {
                        final f = filters[i];
                        final selected = _selectedFilter == f;
                        return GestureDetector(
                          onTap: () {
                            setState(() => _selectedFilter = f);
                            _applyFilter();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFF7C5CBF)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected
                                    ? const Color(0xFF7C5CBF)
                                    : AppColors.divider,
                              ),
                            ),
                            child: Text(f,
                                style: TextStyle(
                                    color: selected ? Colors.white : AppColors.textMuted,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600)),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ── List ─────────────────────────────────────────
                  Expanded(
                    child: _filtered.isEmpty
                        ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.bookmark_border,
                              color: AppColors.textMuted.withOpacity(0.4), size: 56),
                          const SizedBox(height: 16),
                          const Text('No saved items yet',
                              style: TextStyle(color: AppColors.textMuted, fontSize: 15)),
                          const SizedBox(height: 6),
                          const Text('Tap the heart on any content to save',
                              style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        ],
                      ),
                    )
                        : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) => _buildCard(_filtered[i]),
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

  Widget _buildCard(LikedItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1035),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card Header ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C5CBF).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _typeLabel(item.type),
                    style: const TextStyle(
                      color: Color(0xFF7C5CBF),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(Icons.bookmark, color: AppColors.gold, size: 20),
              ],
            ),
          ),

          // ── Content ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(
              '"${item.full}"',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontStyle: FontStyle.italic,
                height: 1.6,
                fontFamily: 'Georgia',
              ),
            ),
          ),

          // ── Reference + Date + Actions ──────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.reference,
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatDate(item.savedAt),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.3),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),

                // Share button
                GestureDetector(
                  onTap: () => _shareItem(item),
                  child: Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: const Icon(Icons.share_outlined,
                        color: AppColors.gold, size: 16),
                  ),
                ),

                const SizedBox(width: 8),

                // Unlike button
                GestureDetector(
                  onTap: () async {
                    await LikeService.toggleLike(
                      type: item.type,
                      index: item.index,
                      reference: item.reference,
                      full: item.full,
                      savedAt: item.savedAt,
                    );
                    _loadItems();
                  },
                  child: Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFE05C5C).withOpacity(0.1),
                      border: Border.all(color: const Color(0xFFE05C5C).withOpacity(0.4)),
                    ),
                    child: const Icon(Icons.favorite,
                        color: Color(0xFFE05C5C), size: 16),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}