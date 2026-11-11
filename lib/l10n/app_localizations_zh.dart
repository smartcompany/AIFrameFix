// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'AI Frame Fix';

  @override
  String get brandName => 'FRAME / FIX';

  @override
  String get heroEyebrow => 'EXTRACT';

  @override
  String get heroTitle => 'THE MOMENT.';

  @override
  String get heroSubtitle => '将任意帧变为照片 — 精准、快速、无损。';

  @override
  String get selectVideo => '选择视频';

  @override
  String get shareAppTooltip => '分享应用';

  @override
  String shareAppMessage(String appTitle, String url) {
    return '试试 $appTitle — 将视频任意帧提取为照片。\n$url';
  }

  @override
  String get unsupportedVideoFormat => '部分视频格式可能不受支持。请选择其他视频。';

  @override
  String get videoNotSelected => '未选择视频。';

  @override
  String videoPickError(String error) {
    return '选择视频时出错：$error';
  }

  @override
  String get frameEditor => 'FRAME / EDITOR';

  @override
  String get videoNotSelectedError => '未选择视频文件。';

  @override
  String get cannotLoadVideo => '无法加载视频';

  @override
  String get retry => '重试';

  @override
  String get currentFrame => 'CURRENT FRAME';

  @override
  String get playbackSection => 'PLAYBACK / 01';

  @override
  String get scrubSpeed => '浏览速度';

  @override
  String get scrubSpeedHint => '选择时间轴移动的精确程度。';

  @override
  String get speedSnail => '蜗牛';

  @override
  String get chooseSaveMethod => '选择保存方式';

  @override
  String get saveToAlbumWithAd => '观看广告并保存到相册';

  @override
  String get saveToFileWithAd => '观看广告并保存为文件';

  @override
  String get shareWithAd => '观看广告并分享';

  @override
  String get savedToAlbum => '已保存到相册！';

  @override
  String get view => '查看';

  @override
  String get openFile => '打开文件';

  @override
  String get savedFramePreview => '已保存的帧';

  @override
  String get fileOpenFailed => '无法打开文件，改为显示预览。';

  @override
  String saveToAlbumFailed(String error) {
    return '保存到相册失败：$error';
  }

  @override
  String fileSaved(String name) {
    return '文件已保存：$name';
  }

  @override
  String fileSaveFailed(String error) {
    return '文件保存失败：$error';
  }

  @override
  String shareFailed(String error) {
    return '分享失败：$error';
  }

  @override
  String get videoFrameShareText => '视频帧';

  @override
  String errorSavingFrame(String error) {
    return '保存帧时出错：$error';
  }

  @override
  String get tabSettings => '设置';

  @override
  String get tabMetadata => '元数据';

  @override
  String get sectionOutput => '输出';

  @override
  String get quality => '质量';

  @override
  String get qualityHint => '较低的压缩质量会减小文件大小，但照片质量会略有下降。';

  @override
  String get sectionMetadata => '元数据';

  @override
  String get metadataToggleHint => '如果可用，会将创建日期、GPS 位置等元数据添加到导出的图像中。';

  @override
  String get sectionEditor => '编辑器';

  @override
  String get timeFormat => '时间格式';

  @override
  String get timeFormatTitle => '时间格式';

  @override
  String get timeFormatFrames => '帧';

  @override
  String get timeFormatTime => '时间';

  @override
  String get noVideoLoaded => '未加载视频';

  @override
  String get fileInspector => 'FILE / INSPECTOR';

  @override
  String fieldsCount(int count) {
    return '$count 项';
  }

  @override
  String get metaType => '类型';

  @override
  String get metaTypeVideo => '视频';

  @override
  String get metaCreated => '创建时间';

  @override
  String metaCreatedToday(String time) {
    return '今天 $time';
  }

  @override
  String get metaDimensions => '分辨率';

  @override
  String get metaDuration => '时长';

  @override
  String get metaFrameRate => '帧率';

  @override
  String get metaKind => '种类';

  @override
  String get metaCodec => '编解码器';

  @override
  String get metaSize => '大小';

  @override
  String get metaSoftware => '软件';

  @override
  String get unknown => '未知';

  @override
  String get iconProcessorTitle => '图标处理器';

  @override
  String get iconProcessorHeading => '去除圆角与白边';

  @override
  String get iconProcessorDesc => '选择图标图像以去除圆角和白边';

  @override
  String get processing => '处理中...';

  @override
  String get processImage => '处理图像';

  @override
  String get selectImageFirst => '请先选择图像';

  @override
  String get selectIconImage => '选择图标图像';

  @override
  String errorSelectingImage(String error) {
    return '选择图像出错：$error';
  }

  @override
  String get imageProcessedSuccess => '图像已处理并保存！';

  @override
  String errorProcessingImage(String error) {
    return '处理图像出错：$error';
  }

  @override
  String get saveToAlbum => '保存到相册';

  @override
  String get saveToFile => '保存到文件';

  @override
  String get share => '分享';

  @override
  String get sectionRemoveAds => '移除广告';

  @override
  String get removeAdsTitle => '移除广告';

  @override
  String get removeAdsDescription => '一次购买，永久无广告保存和分享。';

  @override
  String get removeAdsPurchased => '广告已移除，感谢支持！';

  @override
  String get purchase => '购买';

  @override
  String get restorePurchases => '恢复购买';

  @override
  String get purchaseUnavailable => '商店暂时不可用。';

  @override
  String purchaseFailed(String error) {
    return '购买失败：$error';
  }

  @override
  String get restoreNotFound => '没有可恢复的购买记录。';

  @override
  String removeAdsWithPrice(String price) {
    return '移除广告（$price）';
  }
}
