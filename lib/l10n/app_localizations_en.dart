// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AI Frame Fix';

  @override
  String get brandName => 'FRAME / FIX';

  @override
  String get heroEyebrow => 'EXTRACT';

  @override
  String get heroTitle => 'THE MOMENT.';

  @override
  String get heroSubtitle =>
      'Turn any frame into a photograph — precise, fast, and lossless.';

  @override
  String get selectVideo => 'SELECT VIDEO';

  @override
  String get shareAppTooltip => 'Share app';

  @override
  String shareAppMessage(String appTitle, String url) {
    return 'Try $appTitle — extract any video frame as a photo.\n$url';
  }

  @override
  String get unsupportedVideoFormat =>
      'Some video formats may not be supported. Please choose another video.';

  @override
  String get videoNotSelected => 'No video was selected.';

  @override
  String videoPickError(String error) {
    return 'An error occurred while selecting a video: $error';
  }

  @override
  String get frameEditor => 'FRAME / EDITOR';

  @override
  String get videoNotSelectedError => 'No video file was selected.';

  @override
  String get cannotLoadVideo => 'Unable to load video';

  @override
  String get retry => 'Retry';

  @override
  String get currentFrame => 'CURRENT FRAME';

  @override
  String get playbackSection => 'PLAYBACK / 01';

  @override
  String get scrubSpeed => 'SCRUB SPEED';

  @override
  String get scrubSpeedHint => 'Choose how precisely the timeline moves.';

  @override
  String get speedSnail => 'Snail';

  @override
  String get chooseSaveMethod => 'Choose save method';

  @override
  String get saveToAlbumWithAd => 'Watch ad & save to album';

  @override
  String get saveToFileWithAd => 'Watch ad & save to file';

  @override
  String get shareWithAd => 'Watch ad & share';

  @override
  String get savedToAlbum => 'Saved to album!';

  @override
  String get view => 'View';

  @override
  String get openFile => 'Open file';

  @override
  String get savedFramePreview => 'SAVED FRAME';

  @override
  String get fileOpenFailed =>
      'Could not open the file. Showing a preview instead.';

  @override
  String saveToAlbumFailed(String error) {
    return 'Failed to save to album: $error';
  }

  @override
  String fileSaved(String name) {
    return 'File saved: $name';
  }

  @override
  String fileSaveFailed(String error) {
    return 'Failed to save file: $error';
  }

  @override
  String shareFailed(String error) {
    return 'Share failed: $error';
  }

  @override
  String get videoFrameShareText => 'Video frame';

  @override
  String errorSavingFrame(String error) {
    return 'Error saving frame: $error';
  }

  @override
  String get tabSettings => 'SETTINGS';

  @override
  String get tabMetadata => 'METADATA';

  @override
  String get sectionOutput => 'OUTPUT';

  @override
  String get quality => 'Quality';

  @override
  String get qualityHint =>
      'A smaller compression quality results in a smaller file size with a slightly degraded photo quality.';

  @override
  String get sectionMetadata => 'METADATA';

  @override
  String get metadataToggleHint =>
      'Adds creation date, GPS location and other metadata to exported images, if available.';

  @override
  String get sectionEditor => 'EDITOR';

  @override
  String get timeFormat => 'Time Format';

  @override
  String get timeFormatTitle => 'TIME FORMAT';

  @override
  String get timeFormatFrames => 'Frames';

  @override
  String get timeFormatTime => 'Time';

  @override
  String get noVideoLoaded => 'NO VIDEO LOADED';

  @override
  String get fileInspector => 'FILE / INSPECTOR';

  @override
  String fieldsCount(int count) {
    return '$count FIELDS';
  }

  @override
  String get metaType => 'Type';

  @override
  String get metaTypeVideo => 'Video';

  @override
  String get metaCreated => 'Created';

  @override
  String metaCreatedToday(String time) {
    return 'Today at $time';
  }

  @override
  String get metaDimensions => 'Dimensions';

  @override
  String get metaDuration => 'Duration';

  @override
  String get metaFrameRate => 'FrameRate';

  @override
  String get metaKind => 'Kind';

  @override
  String get metaCodec => 'Codec';

  @override
  String get metaSize => 'Size';

  @override
  String get metaSoftware => 'Software';

  @override
  String get unknown => 'Unknown';

  @override
  String get iconProcessorTitle => 'Icon Processor';

  @override
  String get iconProcessorHeading => 'Remove Rounded Corners & White Border';

  @override
  String get iconProcessorDesc =>
      'Select an icon image to remove rounded corners and white borders';

  @override
  String get processing => 'Processing...';

  @override
  String get processImage => 'Process Image';

  @override
  String get selectImageFirst => 'Select Image First';

  @override
  String get selectIconImage => 'Select Icon Image';

  @override
  String errorSelectingImage(String error) {
    return 'Error selecting image: $error';
  }

  @override
  String get imageProcessedSuccess => 'Image processed and saved successfully!';

  @override
  String errorProcessingImage(String error) {
    return 'Error processing image: $error';
  }

  @override
  String get saveToAlbum => 'Save to album';

  @override
  String get saveToFile => 'Save to file';

  @override
  String get share => 'Share';

  @override
  String get sectionRemoveAds => 'REMOVE ADS';

  @override
  String get removeAdsTitle => 'Remove ads';

  @override
  String get removeAdsDescription =>
      'One-time purchase. Save and share without ads, forever.';

  @override
  String get removeAdsPurchased => 'Ads removed. Thank you!';

  @override
  String get purchase => 'Buy';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get purchaseUnavailable => 'The store is unavailable right now.';

  @override
  String purchaseFailed(String error) {
    return 'Purchase failed: $error';
  }

  @override
  String get restoreNotFound => 'No purchase to restore.';

  @override
  String removeAdsWithPrice(String price) {
    return 'Remove ads ($price)';
  }
}
