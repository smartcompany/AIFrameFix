import 'dart:async';

import 'package:flutter/material.dart';
import 'package:movie_manager/l10n/app_localizations.dart';

import '../services/purchase_service.dart';

/// 광고 제거 결제 UI 동작(구매/복원/결과 안내)을 화면 간에 공유
mixin RemoveAdsPurchaseMixin<T extends StatefulWidget> on State<T> {
  StreamSubscription<String>? _purchaseErrorSubscription;

  @override
  void initState() {
    super.initState();
    _purchaseErrorSubscription =
        PurchaseService.shared.errors.listen(_showPurchaseError);
    PurchaseService.shared.isAdFree.addListener(_onAdFreeChanged);
  }

  @override
  void dispose() {
    _purchaseErrorSubscription?.cancel();
    PurchaseService.shared.isAdFree.removeListener(_onAdFreeChanged);
    super.dispose();
  }

  /// 광고 제거 상품 라벨 (가격 조회 전에는 가격 없이 표시)
  String removeAdsLabel(AppLocalizations l10n) {
    final price = PurchaseService.shared.removeAdsProduct.value?.price;
    if (price == null) return l10n.removeAdsTitle;
    return l10n.removeAdsWithPrice(price);
  }

  Future<void> buyRemoveAds() async {
    final purchase = PurchaseService.shared;
    if (purchase.removeAdsProduct.value == null) {
      _showSnackBar(AppLocalizations.of(context).purchaseUnavailable);
      return;
    }
    await purchase.buyRemoveAds();
  }

  Future<void> restoreRemoveAds() async {
    await PurchaseService.shared.restorePurchases();
    if (!mounted) return;
    if (PurchaseService.shared.isAdFree.value) return;
    _showSnackBar(AppLocalizations.of(context).restoreNotFound);
  }

  void _onAdFreeChanged() {
    if (!mounted) return;
    if (!PurchaseService.shared.isAdFree.value) return;
    _showSnackBar(AppLocalizations.of(context).removeAdsPurchased);
  }

  void _showPurchaseError(String error) {
    if (!mounted) return;
    _showSnackBar(AppLocalizations.of(context).purchaseFailed(error));
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
