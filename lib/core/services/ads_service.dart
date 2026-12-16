import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../constants/app_constants.dart';

class AdsService {
  AdsService._();
  static final AdsService instance = AdsService._();

  bool _isInitialized = false;
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoaded = false;

  bool get isSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<void> initialize() async {
    if (!isSupported) {
      debugPrint('[AdsService] Google Mobile Ads is only supported on Android and iOS.');
      return;
    }
    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      loadInterstitialAd();
      debugPrint('[AdsService] Google Mobile Ads initialized successfully with TEST ad IDs.');
    } catch (e) {
      debugPrint('[AdsService] Initialization error: $e');
    }
  }

  // Interstitial Ad
  void loadInterstitialAd() {
    if (!isSupported || !_isInitialized) return;

    final adUnitId = AppConstants.interstitialAdUnitId;
    if (adUnitId.isEmpty) return;

    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialAdLoaded = true;
          debugPrint('[AdsService] Test Interstitial Ad loaded.');
          _setInterstitialCallbacks(ad);
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
          _isInterstitialAdLoaded = false;
          debugPrint('[AdsService] Failed to load interstitial ad: ${error.message}');
        },
      ),
    );
  }

  void _setInterstitialCallbacks(InterstitialAd ad) {
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _isInterstitialAdLoaded = false;
        loadInterstitialAd(); // Preload next interstitial
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _isInterstitialAdLoaded = false;
        loadInterstitialAd();
      },
    );
  }

  void showInterstitialAd({VoidCallback? onComplete}) {
    if (_isInterstitialAdLoaded && _interstitialAd != null) {
      _interstitialAd!.show();
      onComplete?.call();
    } else {
      debugPrint('[AdsService] Interstitial ad not ready yet.');
      onComplete?.call();
      loadInterstitialAd();
    }
  }

  void dispose() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
  }
}
