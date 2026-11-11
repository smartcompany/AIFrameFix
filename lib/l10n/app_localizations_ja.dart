// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'AI Frame Fix';

  @override
  String get brandName => 'FRAME / FIX';

  @override
  String get heroEyebrow => 'EXTRACT';

  @override
  String get heroTitle => 'THE MOMENT.';

  @override
  String get heroSubtitle => 'どのフレームも写真に — 精密・高速・ロスレスで。';

  @override
  String get selectVideo => '動画を選択';

  @override
  String get shareAppTooltip => 'アプリを共有';

  @override
  String shareAppMessage(String appTitle, String url) {
    return '$appTitle — 動画フレームを写真として抽出できます。\n$url';
  }

  @override
  String get unsupportedVideoFormat =>
      '一部の動画形式はサポートされていない場合があります。別の動画を選択してください。';

  @override
  String get videoNotSelected => '動画が選択されていません。';

  @override
  String videoPickError(String error) {
    return '動画の選択中にエラーが発生しました: $error';
  }

  @override
  String get frameEditor => 'FRAME / EDITOR';

  @override
  String get videoNotSelectedError => '動画ファイルが選択されていません。';

  @override
  String get cannotLoadVideo => '動画を読み込めません';

  @override
  String get retry => '再試行';

  @override
  String get currentFrame => 'CURRENT FRAME';

  @override
  String get playbackSection => 'PLAYBACK / 01';

  @override
  String get scrubSpeed => 'スクラブ速度';

  @override
  String get scrubSpeedHint => 'タイムラインの移動精度を選択してください。';

  @override
  String get speedSnail => 'スネイル';

  @override
  String get chooseSaveMethod => '保存方法を選択';

  @override
  String get saveToAlbumWithAd => '広告を見てアルバムに保存';

  @override
  String get saveToFileWithAd => '広告を見てファイルに保存';

  @override
  String get shareWithAd => '広告を見て共有';

  @override
  String get savedToAlbum => 'アルバムに保存しました！';

  @override
  String get view => '表示';

  @override
  String get openFile => 'ファイルを開く';

  @override
  String get savedFramePreview => '保存したフレーム';

  @override
  String get fileOpenFailed => 'ファイルを開けないため、プレビューを表示します。';

  @override
  String saveToAlbumFailed(String error) {
    return 'アルバムへの保存に失敗: $error';
  }

  @override
  String fileSaved(String name) {
    return 'ファイルを保存しました: $name';
  }

  @override
  String fileSaveFailed(String error) {
    return 'ファイルの保存に失敗: $error';
  }

  @override
  String shareFailed(String error) {
    return '共有に失敗: $error';
  }

  @override
  String get videoFrameShareText => '動画フレーム';

  @override
  String errorSavingFrame(String error) {
    return 'フレーム保存エラー: $error';
  }

  @override
  String get tabSettings => '設定';

  @override
  String get tabMetadata => 'メタデータ';

  @override
  String get sectionOutput => '出力';

  @override
  String get quality => '品質';

  @override
  String get qualityHint => '圧縮品質を下げるとファイルサイズは小さくなりますが、写真の品質は少し低下します。';

  @override
  String get sectionMetadata => 'メタデータ';

  @override
  String get metadataToggleHint => '可能な場合、作成日・GPS位置などのメタデータを書き出した画像に追加します。';

  @override
  String get sectionEditor => 'エディター';

  @override
  String get timeFormat => '時間形式';

  @override
  String get timeFormatTitle => '時間形式';

  @override
  String get timeFormatFrames => 'フレーム';

  @override
  String get timeFormatTime => '時間';

  @override
  String get noVideoLoaded => '動画が読み込まれていません';

  @override
  String get fileInspector => 'FILE / INSPECTOR';

  @override
  String fieldsCount(int count) {
    return '$count 項目';
  }

  @override
  String get metaType => '種類';

  @override
  String get metaTypeVideo => '動画';

  @override
  String get metaCreated => '作成日';

  @override
  String metaCreatedToday(String time) {
    return '今日 $time';
  }

  @override
  String get metaDimensions => '解像度';

  @override
  String get metaDuration => '長さ';

  @override
  String get metaFrameRate => 'フレームレート';

  @override
  String get metaKind => '種別';

  @override
  String get metaCodec => 'コーデック';

  @override
  String get metaSize => 'サイズ';

  @override
  String get metaSoftware => 'ソフトウェア';

  @override
  String get unknown => '不明';

  @override
  String get iconProcessorTitle => 'アイコンプロセッサ';

  @override
  String get iconProcessorHeading => '角丸と白い枠を削除';

  @override
  String get iconProcessorDesc => '角丸と白い枠を削除するアイコン画像を選択してください';

  @override
  String get processing => '処理中...';

  @override
  String get processImage => '画像を処理';

  @override
  String get selectImageFirst => '先に画像を選択';

  @override
  String get selectIconImage => 'アイコン画像を選択';

  @override
  String errorSelectingImage(String error) {
    return '画像選択エラー: $error';
  }

  @override
  String get imageProcessedSuccess => '画像を処理して保存しました！';

  @override
  String errorProcessingImage(String error) {
    return '画像処理エラー: $error';
  }

  @override
  String get saveToAlbum => 'アルバムに保存';

  @override
  String get saveToFile => 'ファイルに保存';

  @override
  String get share => '共有';

  @override
  String get sectionRemoveAds => '広告削除';

  @override
  String get removeAdsTitle => '広告を削除';

  @override
  String get removeAdsDescription => '一度の購入で、広告なしで保存・共有できます。';

  @override
  String get removeAdsPurchased => '広告が削除されました。ありがとうございます！';

  @override
  String get purchase => '購入';

  @override
  String get restorePurchases => '購入を復元';

  @override
  String get purchaseUnavailable => '現在ストアを利用できません。';

  @override
  String purchaseFailed(String error) {
    return '購入に失敗しました: $error';
  }

  @override
  String get restoreNotFound => '復元できる購入履歴がありません。';

  @override
  String removeAdsWithPrice(String price) {
    return '広告を削除 ($price)';
  }
}
