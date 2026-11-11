import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:file_selector/file_selector.dart';
import 'package:movie_manager/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';
import '../services/ad_service.dart';
import 'video_player_screen.dart';

class VideoSelectionScreen extends StatefulWidget {
  const VideoSelectionScreen({super.key});

  @override
  State<VideoSelectionScreen> createState() => _VideoSelectionScreenState();
}

class _VideoSelectionScreenState extends State<VideoSelectionScreen>
    with SingleTickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  late final AnimationController _intro;
  late final Animation<double> _fadeBrand;
  late final Animation<Offset> _slideBrand;
  late final Animation<double> _fadeVisual;
  late final Animation<double> _fadeCta;

  static const Color _ink = Color(0xFFF4F1EA);
  static const Color _slate = Color(0xFF9DA7B3);
  static const Color _accent = Color(0xFFFF6B35);

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _fadeBrand = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
    );
    _slideBrand = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
    ));
    _fadeVisual = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.25, 0.75, curve: Curves.easeOutCubic),
    );
    _fadeCta = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.5, 1.0, curve: Curves.easeOutCubic),
    );
    _intro.forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  Future<String?> _resolveUsableVideoPath(XFile file) async {
    try {
      final rawPath = file.path;
      if (rawPath.isNotEmpty && await File(rawPath).exists()) {
        return rawPath;
      }

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        return null;
      }

      final rawName = file.name;
      final hasExt =
          rawName.contains('.') && rawName.split('.').last.isNotEmpty;
      final ext = hasExt ? rawName.split('.').last.toLowerCase() : 'mp4';
      final tempPath =
          '${Directory.systemTemp.path}/picked_video_${DateTime.now().millisecondsSinceEpoch}.$ext';
      final tempFile = File(tempPath);
      await tempFile.writeAsBytes(bytes, flush: true);
      return tempFile.path;
    } catch (e) {
      print('DEBUG: _resolveUsableVideoPath 에러: $e');
      return null;
    }
  }

  Future<void> _requestPermissions() async {
    if (Platform.isMacOS) {
      return;
    }
    await [
      Permission.photos,
      Permission.videos,
      Permission.storage,
    ].request();
  }

  static const _fallbackShareUrl =
      'https://ai-frame-fix-server.vercel.app/applink';

  Future<void> _shareApp([Rect? shareOrigin]) async {
    final l10n = AppLocalizations.of(context);
    final url = AdService.shared.downloadUrl?.trim().isNotEmpty == true
        ? AdService.shared.downloadUrl!.trim()
        : _fallbackShareUrl;
    final message = l10n.shareAppMessage(l10n.appTitle, url);

    try {
      await Share.share(
        message,
        subject: l10n.appTitle,
        sharePositionOrigin: shareOrigin,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.shareFailed(e.toString())),
        ),
      );
    }
  }

  Future<void> _pickVideo() async {
    try {
      setState(() => _isLoading = true);
      print('DEBUG: _pickVideo 시작');

      String? videoPath;

      if (Platform.isMacOS || Platform.isAndroid) {
        print('DEBUG: macOS/Android에서 파일 선택 다이얼로그 열기');
        try {
          const XTypeGroup videoTypeGroup = XTypeGroup(
            label: 'videos',
            extensions: ['mp4', 'mov', 'avi', 'mkv', 'webm', 'm4v'],
          );
          print('DEBUG: openFile 호출 전');
          final XFile? file = await openFile(
            acceptedTypeGroups: [videoTypeGroup],
          );
          print('DEBUG: openFile 완료, file: ${file?.path}');
          if (file != null) {
            videoPath = await _resolveUsableVideoPath(file);
            print('DEBUG: 변환된 videoPath: $videoPath');
          }
        } catch (e, stackTrace) {
          print('DEBUG: openFile 에러: $e');
          print('DEBUG: stackTrace: $stackTrace');
          rethrow;
        }
      } else {
        print('DEBUG: iOS/Android에서 image_picker 사용');
        await _requestPermissions();

        try {
          final XFile? video = await _picker.pickVideo(
            source: ImageSource.gallery,
            maxDuration: const Duration(hours: 1),
          );
          videoPath = video?.path;
        } catch (e) {
          print('DEBUG: pickVideo 에러: $e');
          final errorMessage = e.toString();
          final isSpecificFormatError =
              errorMessage.contains('invalid_image') ||
                  errorMessage.contains('quicktime-movie') ||
                  errorMessage.contains('NSItemProviderErrorDomain');

          if (isSpecificFormatError && mounted) {
            print('DEBUG: 에러 발생했지만 플레이어 화면으로 이동');
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    VideoPlayerScreen(
                  videoPath: '',
                ),
                transitionDuration: Duration.zero,
                reverseTransitionDuration: Duration.zero,
              ),
            ).then((_) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        AppLocalizations.of(context).unsupportedVideoFormat),
                    duration: const Duration(seconds: 5),
                  ),
                );
              }
            });
            return;
          } else {
            rethrow;
          }
        }
      }

      print('DEBUG: videoPath: $videoPath');
      if (videoPath != null && mounted) {
        print('DEBUG: 비디오 플레이어 화면으로 이동');
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                VideoPlayerScreen(
              videoPath: videoPath!,
            ),
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          ),
        );
      } else {
        print('DEBUG: 파일 선택 취소 또는 videoPath가 null');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).videoNotSelected),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      print('DEBUG: _pickVideo 에러: $e');
      if (mounted) {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                VideoPlayerScreen(
              videoPath: '',
            ),
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          ),
        ).then((_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)
                    .videoPickError(e.toString().split(':').first)),
                duration: const Duration(seconds: 5),
              ),
            );
          }
        });
      }
    } finally {
      print('DEBUG: finally 블록 실행, 로딩 상태 해제');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E14),
      body: Stack(
        children: [
          const Positioned.fill(child: _AtmosphereBackground()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SlideTransition(
                    position: _slideBrand,
                    child: FadeTransition(
                      opacity: _fadeBrand,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context).brandName,
                            maxLines: 1,
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                              color: _ink,
                            ),
                          ),
                          Tooltip(
                            message:
                                AppLocalizations.of(context).shareAppTooltip,
                            child: Builder(
                              builder: (buttonContext) {
                                return Material(
                                  color: Colors.transparent,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: () {
                                      final box =
                                          buttonContext.findRenderObject();
                                      final origin =
                                          box is RenderBox && box.hasSize
                                              ? box.localToGlobal(Offset.zero) &
                                                  box.size
                                              : null;
                                      _shareApp(origin);
                                    },
                                    customBorder: const CircleBorder(),
                                    child: Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.12),
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.ios_share,
                                        size: 19,
                                        color: _ink,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                  FadeTransition(
                    opacity: _fadeBrand,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context).heroEyebrow,
                          maxLines: 1,
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 4.8,
                            color: _accent,
                          ),
                        ),
                        const SizedBox(height: 10),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            AppLocalizations.of(context).heroTitle,
                            maxLines: 1,
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 50,
                              fontWeight: FontWeight.w700,
                              height: 0.95,
                              letterSpacing: -2.6,
                              color: _ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: 285,
                          child: Text(
                            AppLocalizations.of(context).heroSubtitle,
                            style: GoogleFonts.dmSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              height: 1.5,
                              color: _slate,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 34),
                  Expanded(
                    flex: 5,
                    child: FadeTransition(
                      opacity: _fadeVisual,
                      child: const _FrameArtwork(),
                    ),
                  ),
                  const SizedBox(height: 28),
                  FadeTransition(
                    opacity: _fadeCta,
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 60,
                            child: Material(
                              color: _accent,
                              borderRadius: BorderRadius.circular(3),
                              child: InkWell(
                                onTap: _isLoading ? null : _pickVideo,
                                borderRadius: BorderRadius.circular(3),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _isLoading
                                          ? const SizedBox(
                                              width: 22,
                                              height: 22,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Color(0xFF0A0E14),
                                              ),
                                            )
                                          : Text(
                                              AppLocalizations.of(context)
                                                  .selectVideo,
                                              style: GoogleFonts.spaceGrotesk(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 1.4,
                                                color: const Color(0xFF0A0E14),
                                              ),
                                            ),
                                      const Icon(
                                        Icons.arrow_outward_rounded,
                                        size: 22,
                                        color: Color(0xFF0A0E14),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 60,
                          height: 60,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            '01',
                            style: GoogleFonts.spaceMono(
                              fontSize: 13,
                              color: _slate,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AtmosphereBackground extends StatelessWidget {
  const _AtmosphereBackground();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.75, -0.35),
          radius: 1.35,
          colors: [
            Color(0xFF253140),
            Color(0xFF111821),
            Color(0xFF080B10),
          ],
          stops: [0.0, 0.48, 1.0],
        ),
      ),
      child: CustomPaint(
        painter: _GridPainter(),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.025)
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

class _FrameArtwork extends StatelessWidget {
  const _FrameArtwork();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 0,
              right: 34,
              top: 26,
              bottom: 0,
              child: Transform.rotate(
                angle: -0.045,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.045),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 26,
              right: 0,
              top: 0,
              bottom: 24,
              child: Transform.rotate(
                angle: 0.035,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF18232F),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.13),
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _ArtworkLinesPainter(),
                        ),
                      ),
                      const Positioned(
                        left: 18,
                        top: 18,
                        child: _CornerMark(),
                      ),
                      Positioned(
                        right: 18,
                        top: 18,
                        child: Text(
                          '00:00:01',
                          style: GoogleFonts.spaceMono(
                            fontSize: 10,
                            letterSpacing: 0.8,
                            color: Colors.white.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                      Center(
                        child: Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6B35),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.35),
                                blurRadius: 24,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Color(0xFF0A0E14),
                            size: 42,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 18,
                        right: 18,
                        bottom: 18,
                        child: Row(
                          children: List.generate(
                            7,
                            (index) => Expanded(
                              child: Container(
                                height: 3,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                color: index == 3
                                    ? const Color(0xFFFF6B35)
                                    : Colors.white.withValues(alpha: 0.16),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CornerMark extends StatelessWidget {
  const _CornerMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(color: Color(0xFFFF6B35), width: 2),
          top: BorderSide(color: Color(0xFFFF6B35), width: 2),
        ),
      ),
    );
  }
}

class _ArtworkLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.055)
      ..strokeWidth = 1;
    for (double x = -size.height; x < size.width; x += 22) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
    final circlePaint = Paint()
      ..color = const Color(0xFFFF6B35).withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      112,
      circlePaint,
    );
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      136,
      circlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
