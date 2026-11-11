import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_manager/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/purchase_service.dart';
import '../widgets/remove_ads_purchase_mixin.dart';

class SettingsScreen extends StatefulWidget {
  final String? videoPath;
  final Duration? videoDuration;
  final int? videoWidth;
  final int? videoHeight;
  final double? frameRate;

  const SettingsScreen({
    super.key,
    this.videoPath,
    this.videoDuration,
    this.videoWidth,
    this.videoHeight,
    this.frameRate,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin, RemoveAdsPurchaseMixin {
  static const _background = Color(0xFF080B10);
  static const _surface = Color(0xFF121922);
  static const _surfaceRaised = Color(0xFF18222D);
  static const _ink = Color(0xFFF4F1EA);
  static const _muted = Color(0xFF8E99A6);
  static const _accent = Color(0xFFFF6B35);

  late TabController _tabController;
  String _imageFormat = 'JPEG';
  int _quality = 95;
  bool _includeMetadata = true;
  String _timeFormat = 'Frames';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _imageFormat = prefs.getString('image_format') ?? 'JPEG';
      _quality = prefs.getInt('image_quality') ?? 95;
      _includeMetadata = prefs.getBool('include_metadata') ?? true;
      _timeFormat = prefs.getString('time_format') ?? 'Frames';
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('image_format', _imageFormat);
    await prefs.setInt('image_quality', _quality);
    await prefs.setBool('include_metadata', _includeMetadata);
    await prefs.setString('time_format', _timeFormat);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 72,
        leading: IconButton(
          icon: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.close_rounded, color: _ink, size: 20),
          ),
          onPressed: () {
            _saveSettings();
            Navigator.pop(context);
          },
        ),
        titleSpacing: 10,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TabBar(
            controller: _tabController,
            labelColor: _ink,
            unselectedLabelColor: _muted,
            indicatorColor: _accent,
            indicatorWeight: 2,
            dividerColor: Colors.white.withValues(alpha: 0.10),
            labelStyle: GoogleFonts.spaceGrotesk(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
            unselectedLabelStyle: GoogleFonts.spaceGrotesk(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
            tabs: [
              Tab(text: AppLocalizations.of(context).tabSettings),
              Tab(text: AppLocalizations.of(context).tabMetadata),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: _SettingsGrid()),
          TabBarView(
            controller: _tabController,
            children: [
              _buildSettingsTab(),
              _buildMetadataTab(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTab() {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
      children: [
        _buildSection(
          index: '01',
          title: l10n.sectionOutput,
          children: [
            _buildSegmentedControl(
              options: const ['JPEG', 'PNG', 'HEIF'],
              selected: _imageFormat,
              onChanged: (value) {
                setState(() => _imageFormat = value);
                _saveSettings();
              },
            ),
            const SizedBox(height: 16),
            Divider(color: Colors.white.withValues(alpha: 0.08), height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.quality,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                  ),
                ),
                Row(
                  children: [
                    _stepButton(
                      icon: Icons.remove_rounded,
                      onPressed: () {
                        if (_quality > 1) {
                          setState(() => _quality = (_quality - 5).clamp(1, 100));
                          _saveSettings();
                        }
                      },
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$_quality%',
                      style: GoogleFonts.spaceMono(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: _accent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _stepButton(
                      icon: Icons.add_rounded,
                      onPressed: () {
                        if (_quality < 100) {
                          setState(() => _quality = (_quality + 5).clamp(1, 100));
                          _saveSettings();
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.qualityHint,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: _muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        _buildSection(
          index: '02',
          title: l10n.sectionMetadata,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n.metadataToggleHint,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: _muted,
                    ),
                  ),
                ),
                Switch(
                  value: _includeMetadata,
                  onChanged: (value) {
                    setState(() => _includeMetadata = value);
                    _saveSettings();
                  },
                  activeThumbColor: _background,
                  activeTrackColor: _accent,
                  inactiveThumbColor: _muted,
                  inactiveTrackColor: _surfaceRaised,
                  trackOutlineColor:
                      const WidgetStatePropertyAll(Colors.transparent),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 30),
        _buildSection(
          index: '03',
          title: l10n.sectionEditor,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.timeFormat,
                style: GoogleFonts.spaceGrotesk(
                  color: _ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _timeFormat == 'Frames'
                        ? l10n.timeFormatFrames
                        : l10n.timeFormatTime,
                    style: GoogleFonts.spaceMono(
                      color: _accent,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_outward_rounded,
                    color: _muted,
                    size: 19,
                  ),
                ],
              ),
              onTap: () {
                _showTimeFormatDialog();
              },
            ),
          ],
        ),
        if (PurchaseService.shared.isSupported) ...[
          const SizedBox(height: 30),
          _buildSection(
            index: '04',
            title: l10n.sectionRemoveAds,
            children: [_buildRemoveAdsContent()],
          ),
        ],
      ],
    );
  }

  Widget _buildRemoveAdsContent() {
    final purchase = PurchaseService.shared;
    return AnimatedBuilder(
      animation: Listenable.merge([
        purchase.isAdFree,
        purchase.isPurchasing,
        purchase.removeAdsProduct,
      ]),
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        if (purchase.isAdFree.value) {
          return _buildRemoveAdsRow(
            title: l10n.removeAdsPurchased,
            trailing: const Icon(Icons.check_circle_rounded, color: _accent),
          );
        }
        return Column(
          children: [
            _buildRemoveAdsRow(
              title: l10n.removeAdsTitle,
              subtitle: l10n.removeAdsDescription,
              trailing: _buildBuyButton(),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed:
                    purchase.isPurchasing.value ? null : restoreRemoveAds,
                style: TextButton.styleFrom(foregroundColor: _muted),
                child: Text(l10n.restorePurchases),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRemoveAdsRow({
    required String title,
    String? subtitle,
    required Widget trailing,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: GoogleFonts.spaceGrotesk(
          color: _ink,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                subtitle,
                style: const TextStyle(color: _muted, fontSize: 12),
              ),
            ),
      trailing: trailing,
    );
  }

  Widget _buildBuyButton() {
    final purchase = PurchaseService.shared;
    if (purchase.isPurchasing.value) {
      return const SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2, color: _accent),
      );
    }
    final product = purchase.removeAdsProduct.value;
    return ElevatedButton(
      onPressed: buyRemoveAds,
      style: ElevatedButton.styleFrom(
        backgroundColor: _accent,
        foregroundColor: _background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      child: Text(product?.price ?? AppLocalizations.of(context).purchase),
    );
  }

  Widget _buildMetadataTab() {
    final l10n = AppLocalizations.of(context);
    if (widget.videoPath == null) {
      return Center(
        child: Text(
          l10n.noVideoLoaded,
          style: GoogleFonts.spaceMono(color: _muted, fontSize: 12),
        ),
      );
    }

    final file = File(widget.videoPath!);
    final fileSize = file.existsSync() ? file.lengthSync() : 0;
    final fileSizeMB = (fileSize / (1024 * 1024)).toStringAsFixed(1);
    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
      children: [
        Row(
          children: [
            Text(
              l10n.fileInspector,
              style: GoogleFonts.spaceGrotesk(
                color: _accent,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.4,
              ),
            ),
            const Spacer(),
            Text(
              l10n.fieldsCount(9),
              style: GoogleFonts.spaceMono(
                color: _muted,
                fontSize: 10,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            color: _surface.withValues(alpha: 0.92),
            border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            children: [
              _buildMetadataItem(l10n.metaType, l10n.metaTypeVideo),
              _buildMetadataItem(
                l10n.metaCreated,
                widget.videoPath != null
                    ? l10n.metaCreatedToday(timeStr)
                    : l10n.unknown,
              ),
              _buildMetadataItem(
                l10n.metaDimensions,
                widget.videoWidth != null && widget.videoHeight != null
                    ? '${widget.videoWidth} x ${widget.videoHeight} px'
                    : l10n.unknown,
              ),
              _buildMetadataItem(
                l10n.metaDuration,
                widget.videoDuration != null
                    ? _formatDuration(widget.videoDuration!)
                    : l10n.unknown,
              ),
              _buildMetadataItem(
                l10n.metaFrameRate,
                widget.frameRate != null
                    ? '${widget.frameRate!.toStringAsFixed(0)} fps'
                    : l10n.unknown,
              ),
              _buildMetadataItem(l10n.metaKind, 'MPEG-4 Movie'),
              _buildMetadataItem(l10n.metaCodec, 'H.264'),
              _buildMetadataItem(l10n.metaSize, '$fileSizeMB MB'),
              _buildMetadataItem(
                l10n.metaSoftware,
                'Lavf60.16.100',
                showDivider: false,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetadataItem(
    String label,
    String value, {
    bool showDivider = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 17),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 100,
                  child: Text(
                    label.toUpperCase(),
                    style: GoogleFonts.spaceMono(
                      fontSize: 10,
                      color: _muted,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: _ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (showDivider)
            Divider(
              height: 1,
              color: Colors.white.withValues(alpha: 0.075),
            ),
        ],
      ),
    );
  }

  Widget _stepButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(3),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: _surfaceRaised,
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Icon(icon, color: _ink, size: 18),
      ),
    );
  }

  Widget _buildSection({
    required String index,
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              index,
              style: GoogleFonts.spaceMono(
                fontSize: 10,
                color: _accent,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _ink,
                letterSpacing: 2.2,
              ),
            ),
            const Spacer(),
            Container(width: 28, height: 1, color: _accent),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _surface.withValues(alpha: 0.92),
            border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSegmentedControl({
    required List<String> options,
    required String selected,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _background,
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Row(
        children: options.map((option) {
          final isSelected = option == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(option),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? _accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  option,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.spaceGrotesk(
                    color: isSelected ? _background : _muted,
                    fontSize: 13,
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
  void _showTimeFormatDialog() {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
          borderRadius: BorderRadius.circular(4),
        ),
        title: Text(
          l10n.timeFormatTitle,
          style: GoogleFonts.spaceGrotesk(
            color: _ink,
            fontWeight: FontWeight.w700,
            fontSize: 16,
            letterSpacing: 1.4,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.timeFormatFrames,
                style: GoogleFonts.spaceGrotesk(color: _ink),
              ),
              trailing: _timeFormat == 'Frames'
                  ? const Icon(Icons.check_rounded, color: _accent)
                  : null,
              onTap: () {
                setState(() => _timeFormat = 'Frames');
                _saveSettings();
                Navigator.pop(context);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.timeFormatTime,
                style: GoogleFonts.spaceGrotesk(color: _ink),
              ),
              trailing: _timeFormat == 'Time'
                  ? const Icon(Icons.check_rounded, color: _accent)
                  : null,
              onTap: () {
                setState(() => _timeFormat = 'Time');
                _saveSettings();
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class _SettingsGrid extends StatelessWidget {
  const _SettingsGrid();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SettingsGridPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _SettingsGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.018)
      ..strokeWidth = 0.7;
    const step = 32.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
