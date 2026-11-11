import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_manager/l10n/app_localizations.dart';
import 'package:video_player/video_player.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:path/path.dart' as path;
import 'package:macos_file_picker/macos_file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;
import 'package:open_filex/open_filex.dart';
import 'dart:ui' as ui;
import 'settings_screen.dart';
import '../services/ad_service.dart';
import '../services/purchase_service.dart';
import '../widgets/remove_ads_purchase_mixin.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String videoPath;

  const VideoPlayerScreen({
    super.key,
    required this.videoPath,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen>
    with RemoveAdsPurchaseMixin {
  static const _background = Color(0xFF080B10);
  static const _surface = Color(0xFF121922);
  static const _surfaceRaised = Color(0xFF1A2531);
  static const _ink = Color(0xFFF4F1EA);
  static const _muted = Color(0xFF8E99A6);
  static const _accent = Color(0xFFFF6B35);

  static const MethodChannel _channel = MethodChannel('video_frame_extractor');
  static const MethodChannel _fileSaveChannel = MethodChannel('file_saver');

  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isSaving = false;
  bool _hasError = false;
  String? _errorMessage;
  bool _isContinuousSeeking = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  double _playbackSpeed = 1.0;
  List<ui.Image?> _thumbnailImages = [];
  bool _isLoadingThumbnails = false;
  int? _videoWidth;
  int? _videoHeight;
  double? _frameRate;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      // 빈 경로인 경우 에러 상태로 설정
      if (widget.videoPath.isEmpty) {
        setState(() {
          _hasError = true;
          _errorMessage = AppLocalizations.of(context).videoNotSelectedError;
          _isInitialized = false;
        });
        return;
      }

      _controller = VideoPlayerController.file(File(widget.videoPath));
      await _controller!.initialize();

      setState(() {
        _isInitialized = true;
        _hasError = false;
        _totalDuration = _controller!.value.duration;
        _currentPosition = _controller!.value.position;
        _videoWidth = _controller!.value.size.width.toInt();
        _videoHeight = _controller!.value.size.height.toInt();
        _frameRate = _controller!.value.size.width > 0
            ? 30.0 // 기본값, 실제로는 비디오에서 가져와야 함
            : null;
      });

      _controller!.addListener(() {
        if (mounted && _controller != null) {
          setState(() {
            _currentPosition = _controller!.value.position;
            _isPlaying = _controller!.value.isPlaying;
          });
        }
      });

      // 썸네일 생성
      _generateThumbnails();
    } catch (e) {
      print('ERROR: 비디오 초기화 실패: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = e.toString();
          _isInitialized = false;
        });
      }
    }
  }

  Future<void> _generateThumbnails() async {
    if (_totalDuration == Duration.zero || widget.videoPath.isEmpty) return;

    setState(() => _isLoadingThumbnails = true);

    try {
      // 적당한 개수의 썸네일 생성 (겹치지 않도록)
      // 벤치마킹 UI처럼 적당한 간격으로 배치 (최대 6-8개)
      final maxThumbnails = 8;
      final videoLengthSeconds = _totalDuration.inSeconds;
      final thumbnailCount = videoLengthSeconds < 15
          ? (videoLengthSeconds / 2).ceil().clamp(4, maxThumbnails)
          : maxThumbnails;

      final List<ui.Image?> thumbnails = [];

      for (int i = 0; i < thumbnailCount; i++) {
        // 첫 번째와 마지막도 포함하도록 시간 계산
        // 0부터 시작해서 마지막까지 균등 분배
        final ratio = thumbnailCount > 1 ? i / (thumbnailCount - 1) : 0.5;

        // 마지막 프레임 근처일 때는 약간 앞으로 이동 (비디오 끝은 프레임이 없을 수 있음)
        var timeMs = (_totalDuration.inMilliseconds * ratio).round();
        if (timeMs >= _totalDuration.inMilliseconds - 100) {
          timeMs = _totalDuration.inMilliseconds - 100;
        }
        timeMs = timeMs.clamp(0, _totalDuration.inMilliseconds - 100);

        try {
          final thumbnailData = await VideoThumbnail.thumbnailData(
            video: widget.videoPath,
            timeMs: timeMs,
            imageFormat: ImageFormat.PNG,
            quality: 75,
          );

          if (thumbnailData != null) {
            final codec = await ui.instantiateImageCodec(thumbnailData);
            final frame = await codec.getNextFrame();
            thumbnails.add(frame.image);
          } else {
            print('WARNING: 썸네일 데이터가 null입니다 (index: $i, timeMs: $timeMs)');
            // 마지막 썸네일이 실패하면 이전 프레임 사용
            if (i == thumbnailCount - 1 && thumbnails.isNotEmpty) {
              thumbnails.add(thumbnails.last);
              print('DEBUG: 마지막 썸네일 실패, 이전 프레임 사용');
            } else {
              thumbnails.add(null);
            }
          }
        } catch (e) {
          print('ERROR: 썸네일 생성 실패 (index: $i, timeMs: $timeMs): $e');
          // 마지막 썸네일이 실패하면 이전 프레임 사용
          if (i == thumbnailCount - 1 && thumbnails.isNotEmpty) {
            thumbnails.add(thumbnails.last);
            print('DEBUG: 마지막 썸네일 생성 실패, 이전 프레임 사용');
          } else {
            thumbnails.add(null);
          }
        }
      }

      if (mounted) {
        setState(() {
          _thumbnailImages = thumbnails;
          _isLoadingThumbnails = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingThumbnails = false);
      }
    }
  }

  void _showSaveOptionsDialog(
      Uint8List imageData, String imageFormat, int quality) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext);
        final isAdFree = PurchaseService.shared.isAdFree.value;
        final showRemoveAds = PurchaseService.shared.isSupported && !isAdFree;
        var optionCount = 0;
        String nextNumber() {
          optionCount += 1;
          return optionCount.toString().padLeft(2, '0');
        }

        Widget option({
          required String number,
          required IconData icon,
          required String label,
          required VoidCallback onTap,
        }) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: _surfaceRaised,
              borderRadius: BorderRadius.circular(3),
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(3),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 62),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(2),
                          border: Border.all(
                            color: _accent.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Icon(icon, color: _accent, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          label,
                          style: GoogleFonts.spaceGrotesk(
                            color: _ink,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        number,
                        style: GoogleFonts.spaceMono(
                          color: _muted,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_outward_rounded,
                        color: _muted,
                        size: 17,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.11),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.48),
                  blurRadius: 34,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'EXPORT / 02',
                      style: GoogleFonts.spaceMono(
                        color: _accent,
                        fontSize: 10,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () => Navigator.pop(dialogContext),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.12),
                          ),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 17,
                          color: _muted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.chooseSaveMethod,
                  style: GoogleFonts.spaceGrotesk(
                    color: _ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 18),
                if (showRemoveAds)
                  option(
                    number: nextNumber(),
                    icon: Icons.block_rounded,
                    label: removeAdsLabel(l10n),
                    onTap: () {
                      Navigator.pop(dialogContext);
                      buyRemoveAds();
                    },
                  ),
                option(
                  number: nextNumber(),
                  icon: Icons.photo_library_outlined,
                  label: isAdFree ? l10n.saveToAlbum : l10n.saveToAlbumWithAd,
                  onTap: () {
                    Navigator.pop(dialogContext);
                    _showAdAndSaveToGallery(imageData, quality);
                  },
                ),
                option(
                  number: nextNumber(),
                  icon: Icons.folder_outlined,
                  label: isAdFree ? l10n.saveToFile : l10n.saveToFileWithAd,
                  onTap: () {
                    Navigator.pop(dialogContext);
                    _showAdAndSaveToFile(imageData, imageFormat);
                  },
                ),
                option(
                  number: nextNumber(),
                  icon: Icons.ios_share_rounded,
                  label: isAdFree ? l10n.share : l10n.shareWithAd,
                  onTap: () {
                    Navigator.pop(dialogContext);
                    _showAdAndShareImage(imageData, imageFormat);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAdAndSaveToGallery(Uint8List imageData, int quality) async {
    // 로딩 다이얼로그 표시
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    await AdService.shared.showFullScreenAd(
      onAdDismissed: () {
        // 로딩 다이얼로그 닫기
        if (mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        }
        _saveToGallery(imageData, quality);
      },
      onAdFailedToShow: () {
        // 로딩 다이얼로그 닫기
        if (mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        }
        // 광고 실패 시에도 저장 진행
        _saveToGallery(imageData, quality);
      },
    );
  }

  Future<void> _showAdAndSaveToFile(
      Uint8List imageData, String imageFormat) async {
    // 로딩 다이얼로그 표시
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    await AdService.shared.showFullScreenAd(
      onAdDismissed: () {
        // 로딩 다이얼로그 닫기
        if (mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        }
        _saveToFile(imageData, imageFormat);
      },
      onAdFailedToShow: () {
        // 로딩 다이얼로그 닫기
        if (mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        }
        // 광고 실패 시에도 저장 진행
        _saveToFile(imageData, imageFormat);
      },
    );
  }

  Future<void> _showAdAndShareImage(
      Uint8List imageData, String imageFormat) async {
    // 로딩 다이얼로그 표시
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    await AdService.shared.showFullScreenAd(
      onAdDismissed: () {
        // 로딩 다이얼로그 닫기
        if (mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        }
        _shareImage(imageData, imageFormat);
      },
      onAdFailedToShow: () {
        // 로딩 다이얼로그 닫기
        if (mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        }
        // 광고 실패 시에도 공유 진행
        _shareImage(imageData, imageFormat);
      },
    );
  }

  void _showImagePreview(Uint8List imageData) {
    if (!mounted) return;
    final title = AppLocalizations.of(context).savedFramePreview;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: _ink,
            title: Text(
              title,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 5,
              child: Image.memory(
                imageData,
                fit: BoxFit.contain,
                gaplessPlayback: true,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showGallerySavedSnackBar(Uint8List imageData) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.savedToAlbum),
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: l10n.view,
            onPressed: () => _showImagePreview(imageData),
          ),
        ),
      );
  }

  Future<void> _openSavedFile(
    String filePath,
    Uint8List imageData,
  ) async {
    var openPath = filePath;
    if (openPath.startsWith('file://')) {
      openPath = Uri.parse(openPath).toFilePath();
    }

    final result = await OpenFilex.open(openPath);
    if (result.type == ResultType.done || !mounted) return;

    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.fileOpenFailed),
      ),
    );
    _showImagePreview(imageData);
  }

  void _showFileSavedSnackBar(
    String filePath,
    Uint8List imageData,
  ) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.fileSaved(path.basename(filePath))),
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: l10n.openFile,
            onPressed: () => _openSavedFile(filePath, imageData),
          ),
        ),
      );
  }

  Future<void> _saveToGallery(Uint8List imageData, int quality) async {
    try {
      final result = await ImageGallerySaver.saveImage(
        imageData,
        quality: quality,
        name: 'frame_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (result is Map && result['isSuccess'] != true) {
        throw Exception(result['errorMessage'] ?? 'Gallery save failed');
      }

      if (mounted) {
        _showGallerySavedSnackBar(imageData);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                AppLocalizations.of(context).saveToAlbumFailed(e.toString())),
          ),
        );
      }
    }
  }

  Future<void> _saveToFile(Uint8List imageData, String imageFormat) async {
    try {
      print(
          'DEBUG: _saveToFile 시작 - 플랫폼: ${Platform.operatingSystem}, 이미지 포맷: $imageFormat');
      if (Platform.isMacOS) {
        print('DEBUG: macOS 파일 저장 시작');
        final defaultFileName =
            'frame_${_currentPosition.inSeconds}s_${DateTime.now().millisecondsSinceEpoch}.${imageFormat.toLowerCase()}';
        print('DEBUG: 파일명: $defaultFileName');
        final MacosFilePicker picker = MacosFilePicker();
        print('DEBUG: MacosFilePicker.pick 호출 시작');
        final result = await picker.pick(
          MacosFilePickerMode.saveFile,
          defaultName: defaultFileName,
          allowedFileExtensions: [imageFormat.toLowerCase()],
        );

        print(
            'DEBUG: macOS 파일 선택 완료, result: ${result?.map((e) => e.path).toList()}');
        if (result == null || result.isEmpty) {
          print('DEBUG: 사용자가 저장 취소');
          return;
        }

        final filePath = result.first.path;
        print('DEBUG: 선택한 파일 경로: $filePath');
        final file = File(filePath);
        try {
          await file.writeAsBytes(imageData);
          print('DEBUG: 파일 저장 완료, 크기: ${imageData.length} bytes');
        } catch (e, stackTrace) {
          print('ERROR: 파일 쓰기 실패');
          print('ERROR: 에러 메시지: $e');
          print('ERROR: 스택 트레이스: $stackTrace');
          rethrow;
        }

        if (mounted) {
          _showFileSavedSnackBar(filePath, imageData);
        }
      } else if (Platform.isIOS) {
        // iOS에서는 네이티브 UIDocumentPickerViewController 사용
        print('DEBUG: iOS 파일 저장 시작');
        final fileName =
            'frame_${_currentPosition.inSeconds}s_${DateTime.now().millisecondsSinceEpoch}.${imageFormat.toLowerCase()}';
        print('DEBUG: 파일명: $fileName');

        // 임시 파일 생성
        final tempDir = Directory.systemTemp;
        final tempFile = File('${tempDir.path}/$fileName');
        print('DEBUG: 임시 파일 경로: ${tempFile.path}');
        await tempFile.writeAsBytes(imageData);
        print('DEBUG: 임시 파일 생성 완료, 크기: ${imageData.length} bytes');

        // 네이티브 MethodChannel을 사용해서 파일 저장 다이얼로그 열기
        print('DEBUG: _fileSaveChannel.invokeMethod 호출 시작');
        String? outputFile;
        try {
          final result = await _fileSaveChannel.invokeMethod('saveFile', {
            'filePath': tempFile.path,
            'fileName': fileName,
          });
          outputFile = result as String?;
          print(
              'DEBUG: _fileSaveChannel.invokeMethod 완료, outputFile: $outputFile');
        } catch (e, stackTrace) {
          print('ERROR: _fileSaveChannel.invokeMethod 실패');
          print('ERROR: 에러 메시지: $e');
          print('ERROR: 스택 트레이스: $stackTrace');
          rethrow;
        }

        if (outputFile != null && outputFile.isNotEmpty) {
          print('DEBUG: 파일 저장 완료: $outputFile');
          if (mounted) {
            _showFileSavedSnackBar(outputFile, imageData);
          }
        } else {
          print('DEBUG: 사용자가 저장 취소');
        }

        // 임시 파일 삭제
        try {
          await tempFile.delete();
          print('DEBUG: 임시 파일 삭제 완료');
        } catch (e) {
          print('WARNING: 임시 파일 삭제 실패: $e');
        }
      } else {
        // Android에서는 file_saver의 saveAs 사용 (SAF)
        print('DEBUG: Android 파일 저장 시작');
        final fileName =
            'frame_${_currentPosition.inSeconds}s_${DateTime.now().millisecondsSinceEpoch}.${imageFormat.toLowerCase()}';
        final dotIndex = fileName.lastIndexOf('.');
        final pureName =
            dotIndex > 0 ? fileName.substring(0, dotIndex) : fileName;
        final extension = dotIndex > 0
            ? fileName.substring(dotIndex + 1).toLowerCase()
            : 'jpg';
        final mimeType = (extension == 'png')
            ? MimeType.png
            : (extension == 'jpg' || extension == 'jpeg')
                ? MimeType.jpeg
                : MimeType.other;

        print('DEBUG: file_saver.saveAs 호출 시작');
        final savedPath = await FileSaver.instance.saveAs(
          name: pureName,
          bytes: imageData,
          fileExtension: extension,
          mimeType: mimeType,
        );
        print('DEBUG: file_saver.saveAs 완료, savedPath: $savedPath');

        if (savedPath != null && savedPath.isNotEmpty) {
          if (mounted) {
            _showFileSavedSnackBar(savedPath, imageData);
          }
        } else {
          print('DEBUG: 사용자가 저장 취소');
        }
      }
      print('DEBUG: _saveToFile 성공 완료');
    } catch (e, stackTrace) {
      print('ERROR: _saveToFile 실패');
      print('ERROR: 에러 메시지: $e');
      print('ERROR: 스택 트레이스: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(AppLocalizations.of(context).fileSaveFailed(e.toString())),
          ),
        );
      }
    }
  }

  Future<void> _shareImage(Uint8List imageData, String imageFormat) async {
    try {
      // 임시 파일 생성
      final tempDir = Directory.systemTemp;
      final fileName =
          'frame_${_currentPosition.inSeconds}s_${DateTime.now().millisecondsSinceEpoch}.${imageFormat.toLowerCase()}';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(imageData);

      // iOS의 공유 시트는 유효한 팝오버 기준 좌표를 요구한다.
      // 광고/다이얼로그가 닫힌 뒤에도 안전한 화면 중앙의 1×1 영역을 사용한다.
      final screenSize = MediaQuery.sizeOf(context);
      final shareOrigin = Rect.fromLTWH(
        screenSize.width / 2,
        screenSize.height / 2,
        1,
        1,
      );

      // 공유
      await Share.shareXFiles(
        [XFile(file.path)],
        text: AppLocalizations.of(context).videoFrameShareText,
        sharePositionOrigin: shareOrigin,
      );

      // 임시 파일 삭제 (공유 후)
      Future.delayed(const Duration(seconds: 2), () {
        try {
          file.deleteSync();
        } catch (e) {
          // 삭제 실패는 무시
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(AppLocalizations.of(context).shareFailed(e.toString())),
          ),
        );
      }
    }
  }

  Future<void> _saveFrame() async {
    if (!_isInitialized) {
      print('ERROR: 비디오가 초기화되지 않았습니다');
      return;
    }

    print('DEBUG: ===== 프레임 저장 시작 =====');
    setState(() => _isSaving = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final imageFormat = prefs.getString('image_format') ?? 'JPEG';
      final quality = prefs.getInt('image_quality') ?? 95;

      Uint8List? uint8list;

      if (Platform.isMacOS) {
        if (_controller == null) {
          throw Exception('Video controller not initialized');
        }

        if (_isPlaying) {
          await _controller!.pause();
        }

        // 화면에 표시된 정확한 위치 사용 (_currentPosition)
        // seek 후 바로 저장할 경우를 위해 약간의 딜레이 후 최신 위치 확인
        await Future.delayed(const Duration(milliseconds: 150));

        // 화면에 표시된 위치를 우선 사용 (사용자가 보는 프레임과 일치)
        var currentPosition = _currentPosition;

        // 마지막 프레임 근처일 때 약간 앞으로 이동 (비디오 끝은 프레임이 없을 수 있음)
        if (currentPosition >=
            _totalDuration - const Duration(milliseconds: 100)) {
          currentPosition = _totalDuration - const Duration(milliseconds: 100);
          print('DEBUG: 마지막 프레임 근처이므로 위치 조정: ${currentPosition.inSeconds}초');
        }

        // 비디오 길이를 초과하지 않도록 보장
        currentPosition =
            currentPosition > _totalDuration ? _totalDuration : currentPosition;
        currentPosition =
            currentPosition < Duration.zero ? Duration.zero : currentPosition;

        final positionInSeconds = currentPosition.inMilliseconds / 1000.0;

        print(
            'DEBUG: 저장할 프레임 위치: ${currentPosition.inSeconds}초 (${currentPosition.inMilliseconds}ms)');
        print(
            'DEBUG: 비디오 총 길이: ${_totalDuration.inSeconds}초 (${_totalDuration.inMilliseconds}ms)');

        try {
          final String? framePath =
              await _channel.invokeMethod('extractFrame', {
            'videoPath': widget.videoPath,
            'positionInSeconds': positionInSeconds,
          });

          if (framePath != null) {
            final file = File(framePath);
            if (await file.exists()) {
              uint8list = await file.readAsBytes();
              await file.delete();
            } else {
              throw Exception('Extracted frame file not found');
            }
          } else {
            throw Exception('Frame path is null');
          }
        } catch (e) {
          print('ERROR: 네이티브 extractFrame 에러: $e');
          rethrow;
        }
      } else {
        // iOS/Android에서도 마지막 프레임 체크
        var savePosition = _currentPosition;
        if (savePosition >=
            _totalDuration - const Duration(milliseconds: 100)) {
          savePosition = _totalDuration - const Duration(milliseconds: 100);
          print('DEBUG: 마지막 프레임 근처이므로 위치 조정: ${savePosition.inSeconds}초');
        }
        savePosition =
            savePosition > _totalDuration ? _totalDuration : savePosition;
        savePosition =
            savePosition < Duration.zero ? Duration.zero : savePosition;

        uint8list = await VideoThumbnail.thumbnailData(
          video: widget.videoPath,
          timeMs: savePosition.inMilliseconds
              .clamp(0, _totalDuration.inMilliseconds),
          imageFormat: ImageFormat.PNG,
          quality: 100,
        );
      }

      if (uint8list != null) {
        // 설정에 따라 이미지 포맷 변환 및 quality 적용
        uint8list = await _convertImageFormat(uint8list, imageFormat, quality);

        // 저장 방법 선택 다이얼로그 표시
        if (mounted) {
          setState(() => _isSaving = false);
          _showSaveOptionsDialog(uint8list, imageFormat, quality);
        }
      } else {
        throw Exception('Failed to extract frame');
      }
    } catch (e) {
      print('ERROR: 프레임 저장 에러: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                AppLocalizations.of(context).errorSavingFrame(e.toString())),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<Uint8List> _convertImageFormat(
      Uint8List imageData, String imageFormat, int quality) async {
    try {
      // PNG로 디코딩
      final decodedImage = img.decodeImage(imageData);
      if (decodedImage == null) {
        print('WARNING: 이미지 디코딩 실패, 원본 반환');
        return imageData;
      }

      Uint8List convertedData;

      switch (imageFormat.toUpperCase()) {
        case 'JPEG':
        case 'JPG':
          // JPEG로 변환
          final jpegData = img.encodeJpg(decodedImage, quality: quality);
          convertedData = Uint8List.fromList(jpegData);
          break;
        case 'HEIF':
          // iOS의 compressWithFile은 변환 실패 시 nil NSData를 Flutter에
          // 전달해 프로세스를 종료할 수 있다. nil을 안전하게 처리하는
          // compressWithList를 사용한다.
          final result = await FlutterImageCompress.compressWithList(
            imageData,
            quality: quality,
            format: CompressFormat.heic,
          );

          if (result.isNotEmpty) {
            convertedData = result;
          } else {
            print('WARNING: HEIF 변환 실패, JPEG로 대체');
            convertedData = Uint8List.fromList(
                img.encodeJpg(decodedImage, quality: quality));
          }
          break;
        case 'PNG':
        default:
          // PNG는 손실 압축 품질 값이 적용되지 않는다. 네이티브 압축
          // 플러그인을 거치지 않고 Dart에서 안전하게 인코딩한다.
          convertedData = Uint8List.fromList(img.encodePng(decodedImage));
          break;
      }

      return convertedData;
    } catch (e) {
      print('ERROR: 이미지 포맷 변환 실패: $e');
      return imageData; // 변환 실패 시 원본 반환
    }
  }

  void _seekToPosition(Duration position) {
    _controller?.seekTo(position);
    // seek 후 즉시 상태 업데이트
    setState(() {
      _currentPosition = position;
    });
  }

  void _togglePlayPause() {
    if (_controller == null) return;
    if (_isPlaying) {
      _controller!.pause();
    } else {
      _controller!.play();
    }
  }

  void _seekFrame(bool forward) {
    if (_controller == null || _totalDuration == Duration.zero) return;
    // 0.01초씩 이동
    final seekDuration = const Duration(milliseconds: 10);
    final newPosition = forward
        ? _currentPosition + seekDuration
        : _currentPosition - seekDuration;

    final clampedPosition = newPosition < Duration.zero
        ? Duration.zero
        : (newPosition > _totalDuration ? _totalDuration : newPosition);

    _seekToPosition(clampedPosition);
  }

  void _startContinuousSeek(bool forward) {
    if (_controller == null || _totalDuration == Duration.zero) return;
    _isContinuousSeeking = true;
    _continuousSeekLoop(forward);
  }

  void _continuousSeekLoop(bool forward) async {
    while (_isContinuousSeeking &&
        _controller != null &&
        _totalDuration != Duration.zero) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!_isContinuousSeeking ||
          _controller == null ||
          _totalDuration == Duration.zero) break;

      // 0.5초마다 0.01초씩 이동
      final seekDuration = const Duration(milliseconds: 10);
      final newPosition = forward
          ? _currentPosition + seekDuration
          : _currentPosition - seekDuration;

      final clampedPosition = newPosition < Duration.zero
          ? Duration.zero
          : (newPosition > _totalDuration ? _totalDuration : newPosition);

      _seekToPosition(clampedPosition);
    }
  }

  void _stopContinuousSeek() {
    _isContinuousSeeking = false;
  }

  void _showPlaybackSpeedDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.78),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55),
                blurRadius: 36,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    AppLocalizations.of(context).playbackSection,
                    style: GoogleFonts.spaceMono(
                      color: _accent,
                      fontSize: 10,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 17,
                        color: _muted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                AppLocalizations.of(context).scrubSpeed,
                style: GoogleFonts.spaceGrotesk(
                  color: _ink,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                AppLocalizations.of(context).scrubSpeedHint,
                style: GoogleFonts.dmSans(
                  color: _muted,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              _buildSpeedOption(
                  AppLocalizations.of(context).speedSnail, 0.01, '01'),
              _buildSpeedOption('0.1x', 0.1, '10'),
              _buildSpeedOption('0.25x', 0.25, '25'),
              _buildSpeedOption('0.5x', 0.5, '50'),
              _buildSpeedOption('1.0x', 1.0, '100'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpeedOption(String label, double speed, String number) {
    final isSelected = (_playbackSpeed - speed).abs() < 0.001; // 부동소수점 비교

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isSelected ? _surfaceRaised : Colors.transparent,
        borderRadius: BorderRadius.circular(3),
        child: InkWell(
          onTap: () {
            setState(() {
              _playbackSpeed = speed;
            });
            _controller?.setPlaybackSpeed(speed);
            Navigator.pop(context);
          },
          borderRadius: BorderRadius.circular(3),
          child: Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: isSelected
                    ? _accent.withValues(alpha: 0.75)
                    : Colors.white.withValues(alpha: 0.07),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: isSelected ? _accent : _background,
                  ),
                  child: Text(
                    number,
                    style: GoogleFonts.spaceMono(
                      color: isSelected ? _background : _muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  label,
                  style: GoogleFonts.spaceGrotesk(
                    color: isSelected ? _ink : _muted,
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                const Spacer(),
                if (isSelected) ...[
                  Container(width: 22, height: 2, color: _accent),
                  const SizedBox(width: 9),
                  const Icon(
                    Icons.check_rounded,
                    color: _accent,
                    size: 18,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(Duration duration) {
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    final milliseconds = duration.inMilliseconds.remainder(1000) ~/ 10;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}.${milliseconds.toString().padLeft(2, '0')}';
  }

  Widget _buildTimelineWithThumbnails() {
    return SizedBox(
      height: 72,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final timelineWidth = constraints.maxWidth;
          final thumbnailWidth = 60.0;
          final thumbnailHeight = 64.0;

          return GestureDetector(
            onHorizontalDragStart: (details) {
              _onTimelineDragStart(details, timelineWidth);
            },
            onHorizontalDragUpdate: (details) {
              _onTimelineDragUpdate(details, timelineWidth);
            },
            onHorizontalDragEnd: (_) {
              // 드래그 종료 시 처리 (필요시)
            },
            onTapDown: (details) {
              _onTimelineTap(details, timelineWidth);
            },
            child: Stack(
              clipBehavior: Clip.none, // 인디케이터가 Stack 밖으로 나가도 보이도록
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: Stack(
                    children: [
                      // 타임라인 전체 배경
                      Container(
                        height: thumbnailHeight,
                        width: timelineWidth,
                        decoration: BoxDecoration(
                          color: _surfaceRaised,
                        ),
                      ),
                      // 썸네일들
                      ...List.generate(_thumbnailImages.length, (index) {
                        final image = _thumbnailImages[index];
                        // 썸네일을 타임라인 전체에 균등하게 배치
                        // 첫 번째와 마지막 썸네일도 타임라인 안에 포함되도록
                        // 0부터 1까지 균등 분배 (첫 번째: 0에 가깝게, 마지막: 1에 가깝게)
                        final ratio = index /
                            (_thumbnailImages.length - 1)
                                .clamp(1, double.infinity);
                        // 썸네일이 타임라인 밖으로 나가지 않도록 계산
                        // 첫 번째는 왼쪽 끝에서 약간 안쪽, 마지막은 오른쪽 끝에서 약간 안쪽
                        final availableWidth = timelineWidth - thumbnailWidth;
                        final left =
                            (availableWidth * ratio).clamp(0.0, availableWidth);

                        return Positioned(
                          left: left,
                          top: 0, // 썸네일을 타임라인 상단에 배치
                          child: GestureDetector(
                            onTap: () {
                              final position = Duration(
                                milliseconds:
                                    (_totalDuration.inMilliseconds * ratio)
                                        .round(),
                              );
                              _seekToPosition(position);
                            },
                            child: Container(
                              width: thumbnailWidth,
                              height: thumbnailHeight,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: image != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(2),
                                      child: RawImage(
                                        image: image,
                                        fit: BoxFit.cover,
                                        color: Colors.black
                                            .withValues(alpha: 0.12),
                                        colorBlendMode: BlendMode.darken,
                                      ),
                                    )
                                  : Container(
                                      color: _surfaceRaised,
                                      child: const Icon(Icons.image,
                                          color: _muted),
                                    ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.13),
                        ),
                      ),
                    ),
                  ),
                ),
                if (_totalDuration != Duration.zero)
                  Positioned(
                    left: (_currentPosition.inMilliseconds /
                            _totalDuration.inMilliseconds *
                            timelineWidth)
                        .clamp(0.0, timelineWidth - 2),
                    top: -4,
                    child: IgnorePointer(
                      child: Column(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: _accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Container(
                            width: 2,
                            height: thumbnailHeight + 4,
                            decoration: BoxDecoration(
                              color: _accent,
                              boxShadow: [
                                BoxShadow(
                                  color: _accent.withValues(alpha: 0.45),
                                  blurRadius: 8,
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
        },
      ),
    );
  }

  void _onTimelineDragStart(DragStartDetails details, double timelineWidth) {
    if (_totalDuration == Duration.zero) return;
    final localX = details.localPosition.dx;
    final clampedX = localX.clamp(0.0, timelineWidth);
    final ratio = clampedX / timelineWidth;
    final position = Duration(
      milliseconds:
          (_totalDuration.inMilliseconds * ratio.clamp(0.0, 1.0)).round(),
    );
    _seekToPosition(position);
  }

  void _onTimelineDragUpdate(DragUpdateDetails details, double timelineWidth) {
    if (_totalDuration == Duration.zero) return;
    final localX = details.localPosition.dx;
    final clampedX = localX.clamp(0.0, timelineWidth);
    final ratio = clampedX / timelineWidth;
    final position = Duration(
      milliseconds:
          (_totalDuration.inMilliseconds * ratio.clamp(0.0, 1.0)).round(),
    );
    setState(() {
      _currentPosition = position;
    });
    _seekToPosition(position);
  }

  void _onTimelineTap(TapDownDetails details, double timelineWidth) {
    if (_totalDuration == Duration.zero) return;
    final localX = details.localPosition.dx;
    final clampedX = localX.clamp(0.0, timelineWidth);
    final ratio = clampedX / timelineWidth;
    final position = Duration(
      milliseconds:
          (_totalDuration.inMilliseconds * ratio.clamp(0.0, 1.0)).round(),
    );
    _seekToPosition(position);
  }

  @override
  void dispose() {
    _controller?.dispose();
    for (var image in _thumbnailImages) {
      image?.dispose();
    }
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _accent),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context).frameEditor,
          style: GoogleFonts.spaceGrotesk(
            color: _ink,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.3,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: _accent),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SettingsScreen(
                    videoPath: widget.videoPath,
                    videoDuration: _totalDuration,
                    videoWidth: _videoWidth,
                    videoHeight: _videoHeight,
                    frameRate: _frameRate,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: _isInitialized || _hasError
          ? _buildVideoPlayer()
          : _buildLoadingView(),
    );
  }

  Widget _buildLoadingView() {
    return const Center(
      child: CircularProgressIndicator(color: _accent),
    );
  }

  Widget _buildVideoPlayer() {
    // 에러가 있거나 컨트롤러가 없을 때 기본 aspect ratio 사용
    final aspectRatio = _controller != null && !_hasError
        ? _controller!.value.aspectRatio
        : 16 / 9; // 기본 비율

    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _hasError ? null : _togglePlayPause,
            child: Center(
              child: AspectRatio(
                aspectRatio: aspectRatio,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // 비디오 또는 검은 배경
                    if (_controller != null && !_hasError)
                      VideoPlayer(_controller!)
                    else
                      Container(
                        color: Colors.black,
                        child: _hasError
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    size: 48,
                                    color: Colors.white54,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    AppLocalizations.of(context)
                                        .cannotLoadVideo,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      setState(() {
                                        _hasError = false;
                                        _errorMessage = null;
                                        _isInitialized = false;
                                      });
                                      _initializeVideo();
                                    },
                                    icon: const Icon(Icons.refresh, size: 18),
                                    label: Text(
                                        AppLocalizations.of(context).retry),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _accent,
                                      foregroundColor: _background,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : const Center(
                                child:
                                    CircularProgressIndicator(color: _accent),
                              ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        _buildControls(),
      ],
    );
  }

  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.10),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                AppLocalizations.of(context).currentFrame,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.8,
                  color: _accent,
                ),
              ),
              const Spacer(),
              Text(
                _formatTime(_currentPosition),
                style: GoogleFonts.spaceMono(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: _ink,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '/',
                  style: GoogleFonts.spaceMono(
                    fontSize: 12,
                    color: _muted,
                  ),
                ),
              ),
              Text(
                _formatTime(_totalDuration),
                style: GoogleFonts.spaceMono(
                  fontSize: 11,
                  color: _muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoadingThumbnails)
            const SizedBox(
              height: 72,
              child: Center(
                child: CircularProgressIndicator(color: _accent),
              ),
            )
          else if (_thumbnailImages.isNotEmpty &&
              _totalDuration != Duration.zero)
            _buildTimelineWithThumbnails(),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _controlButton(
                icon:
                    _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                onTap: _togglePlayPause,
                filled: true,
                size: 54,
              ),
              _controlButton(
                icon: Icons.keyboard_double_arrow_left_rounded,
                onTap: () => _seekFrame(false),
                onLongPressStart: (_) {
                  _isContinuousSeeking = true;
                  _startContinuousSeek(false);
                },
                onLongPressEnd: (_) {
                  _stopContinuousSeek();
                },
              ),
              _controlButton(
                icon: Icons.keyboard_double_arrow_right_rounded,
                onTap: () => _seekFrame(true),
                onLongPressStart: (_) {
                  _isContinuousSeeking = true;
                  _startContinuousSeek(true);
                },
                onLongPressEnd: (_) {
                  _stopContinuousSeek();
                },
              ),
              _controlButton(
                icon: Icons.speed_rounded,
                onTap: _showPlaybackSpeedDialog,
              ),
              _controlButton(
                icon: Icons.download_rounded,
                onTap: _isSaving ? null : _saveFrame,
                accent: true,
                loading: _isSaving,
                size: 54,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _controlButton({
    required IconData icon,
    required VoidCallback? onTap,
    double size = 48,
    bool filled = false,
    bool accent = false,
    bool loading = false,
    GestureLongPressStartCallback? onLongPressStart,
    GestureLongPressEndCallback? onLongPressEnd,
  }) {
    final background = filled ? _accent : _surfaceRaised;
    final foreground = filled
        ? _background
        : accent
            ? _accent
            : _ink;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPressStart: onLongPressStart,
      onLongPressEnd: onLongPressEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(
            color: accent
                ? _accent.withValues(alpha: 0.75)
                : Colors.white.withValues(alpha: filled ? 0 : 0.10),
          ),
        ),
        child: loading
            ? Padding(
                padding: const EdgeInsets.all(15),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foreground,
                ),
              )
            : Icon(icon, color: foreground, size: 25),
      ),
    );
  }
}
