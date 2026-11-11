// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'AI Frame Fix';

  @override
  String get brandName => 'FRAME / FIX';

  @override
  String get heroEyebrow => 'EXTRACT';

  @override
  String get heroTitle => 'THE MOMENT.';

  @override
  String get heroSubtitle => '어떤 프레임이든 사진으로 — 정밀하고, 빠르고, 무손실로.';

  @override
  String get selectVideo => '비디오 선택';

  @override
  String get shareAppTooltip => '앱 공유';

  @override
  String shareAppMessage(String appTitle, String url) {
    return '$appTitle — 비디오 프레임을 사진으로 추출해 보세요.\n$url';
  }

  @override
  String get unsupportedVideoFormat =>
      '일부 비디오 형식은 지원되지 않을 수 있습니다. 다른 비디오를 선택해주세요.';

  @override
  String get videoNotSelected => '비디오를 선택하지 않았습니다.';

  @override
  String videoPickError(String error) {
    return '비디오 선택 중 오류가 발생했습니다: $error';
  }

  @override
  String get frameEditor => 'FRAME / EDITOR';

  @override
  String get videoNotSelectedError => '비디오 파일이 선택되지 않았습니다.';

  @override
  String get cannotLoadVideo => '비디오를 로드할 수 없습니다';

  @override
  String get retry => '다시 시도';

  @override
  String get currentFrame => 'CURRENT FRAME';

  @override
  String get playbackSection => 'PLAYBACK / 01';

  @override
  String get scrubSpeed => '스크럽 속도';

  @override
  String get scrubSpeedHint => '타임라인이 얼마나 정밀하게 이동할지 선택하세요.';

  @override
  String get speedSnail => '슬로우';

  @override
  String get chooseSaveMethod => '저장 방법 선택';

  @override
  String get saveToAlbumWithAd => '광고보고 앨범에 저장';

  @override
  String get saveToFileWithAd => '광고보고 파일에 저장';

  @override
  String get shareWithAd => '광고보고 공유하기';

  @override
  String get savedToAlbum => '앨범에 저장되었습니다!';

  @override
  String get view => '보기';

  @override
  String get openFile => '파일 열기';

  @override
  String get savedFramePreview => '저장된 프레임';

  @override
  String get fileOpenFailed => '파일을 열 수 없어 미리보기를 표시합니다.';

  @override
  String saveToAlbumFailed(String error) {
    return '앨범 저장 실패: $error';
  }

  @override
  String fileSaved(String name) {
    return '파일 저장 완료: $name';
  }

  @override
  String fileSaveFailed(String error) {
    return '파일 저장 실패: $error';
  }

  @override
  String shareFailed(String error) {
    return '공유 실패: $error';
  }

  @override
  String get videoFrameShareText => '비디오 프레임';

  @override
  String errorSavingFrame(String error) {
    return '프레임 저장 오류: $error';
  }

  @override
  String get tabSettings => '설정';

  @override
  String get tabMetadata => '메타데이터';

  @override
  String get sectionOutput => '출력';

  @override
  String get quality => '품질';

  @override
  String get qualityHint => '압축 품질을 낮추면 파일 크기는 작아지지만 사진 품질이 약간 저하됩니다.';

  @override
  String get sectionMetadata => '메타데이터';

  @override
  String get metadataToggleHint =>
      '가능한 경우 생성일, GPS 위치 및 기타 메타데이터를 내보낸 이미지에 추가합니다.';

  @override
  String get sectionEditor => '에디터';

  @override
  String get timeFormat => '시간 형식';

  @override
  String get timeFormatTitle => '시간 형식';

  @override
  String get timeFormatFrames => '프레임';

  @override
  String get timeFormatTime => '시간';

  @override
  String get noVideoLoaded => '불러온 비디오 없음';

  @override
  String get fileInspector => 'FILE / INSPECTOR';

  @override
  String fieldsCount(int count) {
    return '$count개 항목';
  }

  @override
  String get metaType => '유형';

  @override
  String get metaTypeVideo => '비디오';

  @override
  String get metaCreated => '생성일';

  @override
  String metaCreatedToday(String time) {
    return '오늘 $time';
  }

  @override
  String get metaDimensions => '해상도';

  @override
  String get metaDuration => '길이';

  @override
  String get metaFrameRate => '프레임레이트';

  @override
  String get metaKind => '종류';

  @override
  String get metaCodec => '코덱';

  @override
  String get metaSize => '크기';

  @override
  String get metaSoftware => '소프트웨어';

  @override
  String get unknown => '알 수 없음';

  @override
  String get iconProcessorTitle => '아이콘 프로세서';

  @override
  String get iconProcessorHeading => '둥근 모서리 & 흰 테두리 제거';

  @override
  String get iconProcessorDesc => '둥근 모서리와 흰 테두리를 제거할 아이콘 이미지를 선택하세요';

  @override
  String get processing => '처리 중...';

  @override
  String get processImage => '이미지 처리';

  @override
  String get selectImageFirst => '먼저 이미지를 선택하세요';

  @override
  String get selectIconImage => '아이콘 이미지 선택';

  @override
  String errorSelectingImage(String error) {
    return '이미지 선택 오류: $error';
  }

  @override
  String get imageProcessedSuccess => '이미지가 처리되어 저장되었습니다!';

  @override
  String errorProcessingImage(String error) {
    return '이미지 처리 오류: $error';
  }

  @override
  String get saveToAlbum => '앨범에 저장';

  @override
  String get saveToFile => '파일에 저장';

  @override
  String get share => '공유하기';

  @override
  String get sectionRemoveAds => '광고 제거';

  @override
  String get removeAdsTitle => '광고 제거';

  @override
  String get removeAdsDescription => '한 번 결제로 광고 없이 저장·공유할 수 있어요.';

  @override
  String get removeAdsPurchased => '광고가 제거되었습니다. 감사합니다!';

  @override
  String get purchase => '구매';

  @override
  String get restorePurchases => '구매 복원';

  @override
  String get purchaseUnavailable => '지금은 스토어를 사용할 수 없습니다.';

  @override
  String purchaseFailed(String error) {
    return '결제 실패: $error';
  }

  @override
  String get restoreNotFound => '복원할 구매 내역이 없습니다.';

  @override
  String removeAdsWithPrice(String price) {
    return '광고 제거하기 ($price)';
  }
}
