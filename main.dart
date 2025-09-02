import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:google_mobile_ads/google_mobile_ads.dart';

Future<Map<String, dynamic>> loadConfig() async {
  final data = await rootBundle.loadString("config/app_config.json");
  return json.decode(data) as Map<String, dynamic>;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cfg = await loadConfig();
  final admobAppId = cfg["admob"]["appId"] as String;
  // Initialize Google Mobile Ads SDK
  await MobileAds.instance.initialize();
  runApp(VijayAIApp(cfg: cfg));
}

class VijayAIApp extends StatelessWidget {
  final Map<String, dynamic> cfg;
  const VijayAIApp({super.key, required this.cfg});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: cfg["appName"] ?? "VijayAI Connect",
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: HomeScreen(cfg: cfg),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> cfg;
  const HomeScreen({super.key, required this.cfg});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  BannerAd? _banner;
  bool _rewardLoaded = false;
  RewardedAd? _rewardedAd;

  @override
  void initState() {
    super.initState();
    _loadBanner();
    _loadRewarded();
  }

  void _loadBanner() {
    final unitId = widget.cfg["admob"]["bannerUnitId"] as String;
    final ad = BannerAd(
      adUnitId: unitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) => setState(() => _banner = ad as BannerAd),
        onAdFailedToLoad: (ad, err) {
          ad.dispose();
        },
      ),
    );
    ad.load();
  }

  void _loadRewarded() {
    final unitId = widget.cfg["admob"]["rewardedUnitId"] as String;
    RewardedAd.load(
      adUnitId: unitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          setState(() {
            _rewardedAd = ad;
            _rewardLoaded = true;
          });
        },
        onAdFailedToLoad: (err) {
          setState(() => _rewardLoaded = false);
        },
      ),
    );
  }

  @override
  void dispose() {
    _banner?.dispose();
    _rewardedAd?.dispose();
    super.dispose();
  }

  void _showRewarded() {
    final ad = _rewardedAd;
    if (ad == null) return;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        setState(() {
          _rewardedAd = null;
          _rewardLoaded = false;
        });
        _loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (ad, err) {
        ad.dispose();
        setState(() {
          _rewardedAd = null;
          _rewardLoaded = false;
        });
        _loadRewarded();
      },
    );
    ad.show(onUserEarnedReward: (ad, reward) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Reward earned: ${reward.amount} ${reward.type}")),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("VijayAI Connect"),
      ),
      body: Column(
        children: [
          if (_banner != null)
            Container(
              alignment: Alignment.center,
              width: _banner!.size.width.toDouble(),
              height: _banner!.size.height.toDouble(),
              child: AdWidget(ad: _banner!),
            ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Welcome to VijayAI Connect",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Watch a short ad to unlock premium content and support the app.",
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.tonal(
                      onPressed: _rewardLoaded ? _showRewarded : null,
                      child: Text(_rewardLoaded ? "Watch Rewarded Ad" : "Loading Ad..."),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}