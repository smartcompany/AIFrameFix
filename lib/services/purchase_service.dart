import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 광고 제거(비소모성) 인앱 결제 관리
///
/// 광고는 iOS/Android 에서만 노출되므로 결제도 해당 플랫폼에서만 지원합니다.
class PurchaseService {
  PurchaseService._();
  static final PurchaseService shared = PurchaseService._();

  static const String removeAdsProductId = 'com.smartcompany.aiFrameFix.noads';
  static const String _adFreePrefsKey = 'ad_free';

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  final StreamController<String> _errorController =
      StreamController<String>.broadcast();

  /// 광고 제거 구매 여부
  final ValueNotifier<bool> isAdFree = ValueNotifier<bool>(false);

  /// 결제 진행 중 여부
  final ValueNotifier<bool> isPurchasing = ValueNotifier<bool>(false);

  /// 스토어에서 조회한 광고 제거 상품 (조회 전/실패 시 null)
  final ValueNotifier<ProductDetails?> removeAdsProduct =
      ValueNotifier<ProductDetails?>(null);

  /// 결제 실패 메시지 (스토어 원문)
  Stream<String> get errors => _errorController.stream;

  bool get isSupported => !kIsWeb && (Platform.isIOS || Platform.isAndroid);

  Future<void> initialize() async {
    if (!isSupported) return;

    final prefs = await SharedPreferences.getInstance();
    isAdFree.value = prefs.getBool(_adFreePrefsKey) == true;

    try {
      final available = await _iap.isAvailable();
      if (!available) return;

      _purchaseSubscription ??= _iap.purchaseStream.listen(
        _handlePurchaseUpdates,
        onError: (Object error) {
          isPurchasing.value = false;
          _errorController.add(error.toString());
        },
      );

      final response = await _iap.queryProductDetails({removeAdsProductId});
      if (response.productDetails.isNotEmpty) {
        removeAdsProduct.value = response.productDetails.first;
      }

      await _iap.restorePurchases();
    } catch (e) {
      debugPrint('❌ [PurchaseService] 초기화 실패: $e');
    }
  }

  /// 광고 제거 구매 시작. 상품이 없거나 진행 중이면 false.
  Future<bool> buyRemoveAds() async {
    final product = removeAdsProduct.value;
    if (product == null || isPurchasing.value) return false;

    isPurchasing.value = true;
    try {
      return await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
    } catch (e) {
      isPurchasing.value = false;
      _errorController.add(e.toString());
      return false;
    }
  }

  Future<void> restorePurchases() async {
    if (!isSupported) return;
    await _iap.restorePurchases();
  }

  void _handlePurchaseUpdates(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      if (purchase.productID != removeAdsProductId) continue;
      _handlePurchase(purchase);
      if (purchase.pendingCompletePurchase) {
        _iap.completePurchase(purchase);
      }
    }
  }

  void _handlePurchase(PurchaseDetails purchase) {
    switch (purchase.status) {
      case PurchaseStatus.pending:
        isPurchasing.value = true;
        return;
      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        isPurchasing.value = false;
        _setAdFree();
        return;
      case PurchaseStatus.error:
        isPurchasing.value = false;
        final message = purchase.error?.message;
        if (message != null) _errorController.add(message);
        return;
      case PurchaseStatus.canceled:
        isPurchasing.value = false;
        return;
    }
  }

  Future<void> _setAdFree() async {
    isAdFree.value = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_adFreePrefsKey, true);
  }
}
