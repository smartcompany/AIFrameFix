import 'package:flutter/material.dart';
import 'package:share_lib/src/ad_service.dart' as share_lib;
import 'purchase_service.dart';

/// AdService wrapper for backward compatibility
///
/// 실제 구현은 share_lib의 AdService를 사용합니다.
class AdService {
  AdService._() {
    // baseUrl 초기화
    share_lib.AdService.shared.setBaseUrl(
      'https://ai-frame-fix-server.vercel.app',
    );
  }
  static final AdService shared = AdService._();

  bool _settingsLoaded = false;
  bool _isLoadingSettings = false;

  String? get rewardedAdId => share_lib.AdService.shared.rewardedAdId;
  String? get initialAdId => share_lib.AdService.shared.initialAdId;
  String? get downloadUrl => share_lib.AdService.shared.downloadUrl;

  void setBaseUrl(String url) {
    share_lib.AdService.shared.setBaseUrl(url);
  }

  Future<bool> loadSettings() async {
    // 이미 로드했거나 로딩 중이면 재호출하지 않음
    if (_settingsLoaded || _isLoadingSettings) {
      return _settingsLoaded;
    }

    _isLoadingSettings = true;
    try {
      final result = await share_lib.AdService.shared.loadSettings();
      _settingsLoaded = result;
      return result;
    } finally {
      _isLoadingSettings = false;
    }
  }

  Future<void> showFullScreenAd({
    required VoidCallback onAdDismissed,
    VoidCallback? onAdFailedToShow,
  }) async {
    // 광고 제거 구매자는 광고 없이 바로 진행
    if (PurchaseService.shared.isAdFree.value) {
      onAdDismissed();
      return;
    }
    return await share_lib.AdService.shared.showAd(
      onAdDismissed: onAdDismissed,
      onAdFailedToShow: onAdFailedToShow,
    );
  }
}
