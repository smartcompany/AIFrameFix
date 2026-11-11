import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Frame Fix'**
  String get appTitle;

  /// No description provided for @brandName.
  ///
  /// In en, this message translates to:
  /// **'FRAME / FIX'**
  String get brandName;

  /// No description provided for @heroEyebrow.
  ///
  /// In en, this message translates to:
  /// **'EXTRACT'**
  String get heroEyebrow;

  /// No description provided for @heroTitle.
  ///
  /// In en, this message translates to:
  /// **'THE MOMENT.'**
  String get heroTitle;

  /// No description provided for @heroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Turn any frame into a photograph — precise, fast, and lossless.'**
  String get heroSubtitle;

  /// No description provided for @selectVideo.
  ///
  /// In en, this message translates to:
  /// **'SELECT VIDEO'**
  String get selectVideo;

  /// No description provided for @shareAppTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share app'**
  String get shareAppTooltip;

  /// No description provided for @shareAppMessage.
  ///
  /// In en, this message translates to:
  /// **'Try {appTitle} — extract any video frame as a photo.\n{url}'**
  String shareAppMessage(String appTitle, String url);

  /// No description provided for @unsupportedVideoFormat.
  ///
  /// In en, this message translates to:
  /// **'Some video formats may not be supported. Please choose another video.'**
  String get unsupportedVideoFormat;

  /// No description provided for @videoNotSelected.
  ///
  /// In en, this message translates to:
  /// **'No video was selected.'**
  String get videoNotSelected;

  /// No description provided for @videoPickError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while selecting a video: {error}'**
  String videoPickError(String error);

  /// No description provided for @frameEditor.
  ///
  /// In en, this message translates to:
  /// **'FRAME / EDITOR'**
  String get frameEditor;

  /// No description provided for @videoNotSelectedError.
  ///
  /// In en, this message translates to:
  /// **'No video file was selected.'**
  String get videoNotSelectedError;

  /// No description provided for @cannotLoadVideo.
  ///
  /// In en, this message translates to:
  /// **'Unable to load video'**
  String get cannotLoadVideo;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @currentFrame.
  ///
  /// In en, this message translates to:
  /// **'CURRENT FRAME'**
  String get currentFrame;

  /// No description provided for @playbackSection.
  ///
  /// In en, this message translates to:
  /// **'PLAYBACK / 01'**
  String get playbackSection;

  /// No description provided for @scrubSpeed.
  ///
  /// In en, this message translates to:
  /// **'SCRUB SPEED'**
  String get scrubSpeed;

  /// No description provided for @scrubSpeedHint.
  ///
  /// In en, this message translates to:
  /// **'Choose how precisely the timeline moves.'**
  String get scrubSpeedHint;

  /// No description provided for @speedSnail.
  ///
  /// In en, this message translates to:
  /// **'Snail'**
  String get speedSnail;

  /// No description provided for @chooseSaveMethod.
  ///
  /// In en, this message translates to:
  /// **'Choose save method'**
  String get chooseSaveMethod;

  /// No description provided for @saveToAlbumWithAd.
  ///
  /// In en, this message translates to:
  /// **'Watch ad & save to album'**
  String get saveToAlbumWithAd;

  /// No description provided for @saveToFileWithAd.
  ///
  /// In en, this message translates to:
  /// **'Watch ad & save to file'**
  String get saveToFileWithAd;

  /// No description provided for @shareWithAd.
  ///
  /// In en, this message translates to:
  /// **'Watch ad & share'**
  String get shareWithAd;

  /// No description provided for @savedToAlbum.
  ///
  /// In en, this message translates to:
  /// **'Saved to album!'**
  String get savedToAlbum;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @openFile.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get openFile;

  /// No description provided for @savedFramePreview.
  ///
  /// In en, this message translates to:
  /// **'SAVED FRAME'**
  String get savedFramePreview;

  /// No description provided for @fileOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file. Showing a preview instead.'**
  String get fileOpenFailed;

  /// No description provided for @saveToAlbumFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save to album: {error}'**
  String saveToAlbumFailed(String error);

  /// No description provided for @fileSaved.
  ///
  /// In en, this message translates to:
  /// **'File saved: {name}'**
  String fileSaved(String name);

  /// No description provided for @fileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save file: {error}'**
  String fileSaveFailed(String error);

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Share failed: {error}'**
  String shareFailed(String error);

  /// No description provided for @videoFrameShareText.
  ///
  /// In en, this message translates to:
  /// **'Video frame'**
  String get videoFrameShareText;

  /// No description provided for @errorSavingFrame.
  ///
  /// In en, this message translates to:
  /// **'Error saving frame: {error}'**
  String errorSavingFrame(String error);

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'SETTINGS'**
  String get tabSettings;

  /// No description provided for @tabMetadata.
  ///
  /// In en, this message translates to:
  /// **'METADATA'**
  String get tabMetadata;

  /// No description provided for @sectionOutput.
  ///
  /// In en, this message translates to:
  /// **'OUTPUT'**
  String get sectionOutput;

  /// No description provided for @quality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get quality;

  /// No description provided for @qualityHint.
  ///
  /// In en, this message translates to:
  /// **'A smaller compression quality results in a smaller file size with a slightly degraded photo quality.'**
  String get qualityHint;

  /// No description provided for @sectionMetadata.
  ///
  /// In en, this message translates to:
  /// **'METADATA'**
  String get sectionMetadata;

  /// No description provided for @metadataToggleHint.
  ///
  /// In en, this message translates to:
  /// **'Adds creation date, GPS location and other metadata to exported images, if available.'**
  String get metadataToggleHint;

  /// No description provided for @sectionEditor.
  ///
  /// In en, this message translates to:
  /// **'EDITOR'**
  String get sectionEditor;

  /// No description provided for @timeFormat.
  ///
  /// In en, this message translates to:
  /// **'Time Format'**
  String get timeFormat;

  /// No description provided for @timeFormatTitle.
  ///
  /// In en, this message translates to:
  /// **'TIME FORMAT'**
  String get timeFormatTitle;

  /// No description provided for @timeFormatFrames.
  ///
  /// In en, this message translates to:
  /// **'Frames'**
  String get timeFormatFrames;

  /// No description provided for @timeFormatTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeFormatTime;

  /// No description provided for @noVideoLoaded.
  ///
  /// In en, this message translates to:
  /// **'NO VIDEO LOADED'**
  String get noVideoLoaded;

  /// No description provided for @fileInspector.
  ///
  /// In en, this message translates to:
  /// **'FILE / INSPECTOR'**
  String get fileInspector;

  /// No description provided for @fieldsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} FIELDS'**
  String fieldsCount(int count);

  /// No description provided for @metaType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get metaType;

  /// No description provided for @metaTypeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get metaTypeVideo;

  /// No description provided for @metaCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get metaCreated;

  /// No description provided for @metaCreatedToday.
  ///
  /// In en, this message translates to:
  /// **'Today at {time}'**
  String metaCreatedToday(String time);

  /// No description provided for @metaDimensions.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get metaDimensions;

  /// No description provided for @metaDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get metaDuration;

  /// No description provided for @metaFrameRate.
  ///
  /// In en, this message translates to:
  /// **'FrameRate'**
  String get metaFrameRate;

  /// No description provided for @metaKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get metaKind;

  /// No description provided for @metaCodec.
  ///
  /// In en, this message translates to:
  /// **'Codec'**
  String get metaCodec;

  /// No description provided for @metaSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get metaSize;

  /// No description provided for @metaSoftware.
  ///
  /// In en, this message translates to:
  /// **'Software'**
  String get metaSoftware;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @iconProcessorTitle.
  ///
  /// In en, this message translates to:
  /// **'Icon Processor'**
  String get iconProcessorTitle;

  /// No description provided for @iconProcessorHeading.
  ///
  /// In en, this message translates to:
  /// **'Remove Rounded Corners & White Border'**
  String get iconProcessorHeading;

  /// No description provided for @iconProcessorDesc.
  ///
  /// In en, this message translates to:
  /// **'Select an icon image to remove rounded corners and white borders'**
  String get iconProcessorDesc;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get processing;

  /// No description provided for @processImage.
  ///
  /// In en, this message translates to:
  /// **'Process Image'**
  String get processImage;

  /// No description provided for @selectImageFirst.
  ///
  /// In en, this message translates to:
  /// **'Select Image First'**
  String get selectImageFirst;

  /// No description provided for @selectIconImage.
  ///
  /// In en, this message translates to:
  /// **'Select Icon Image'**
  String get selectIconImage;

  /// No description provided for @errorSelectingImage.
  ///
  /// In en, this message translates to:
  /// **'Error selecting image: {error}'**
  String errorSelectingImage(String error);

  /// No description provided for @imageProcessedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Image processed and saved successfully!'**
  String get imageProcessedSuccess;

  /// No description provided for @errorProcessingImage.
  ///
  /// In en, this message translates to:
  /// **'Error processing image: {error}'**
  String errorProcessingImage(String error);

  /// No description provided for @saveToAlbum.
  ///
  /// In en, this message translates to:
  /// **'Save to album'**
  String get saveToAlbum;

  /// No description provided for @saveToFile.
  ///
  /// In en, this message translates to:
  /// **'Save to file'**
  String get saveToFile;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @sectionRemoveAds.
  ///
  /// In en, this message translates to:
  /// **'REMOVE ADS'**
  String get sectionRemoveAds;

  /// No description provided for @removeAdsTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove ads'**
  String get removeAdsTitle;

  /// No description provided for @removeAdsDescription.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase. Save and share without ads, forever.'**
  String get removeAdsDescription;

  /// No description provided for @removeAdsPurchased.
  ///
  /// In en, this message translates to:
  /// **'Ads removed. Thank you!'**
  String get removeAdsPurchased;

  /// No description provided for @purchase.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get purchase;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @purchaseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The store is unavailable right now.'**
  String get purchaseUnavailable;

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase failed: {error}'**
  String purchaseFailed(String error);

  /// No description provided for @restoreNotFound.
  ///
  /// In en, this message translates to:
  /// **'No purchase to restore.'**
  String get restoreNotFound;

  /// No description provided for @removeAdsWithPrice.
  ///
  /// In en, this message translates to:
  /// **'Remove ads ({price})'**
  String removeAdsWithPrice(String price);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
