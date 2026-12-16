import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class InlineAdaptiveBanner extends StatelessWidget {
  const InlineAdaptiveBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text('Anuncio de prueba', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            if (kIsWeb || defaultTargetPlatform != TargetPlatform.android)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Abre la demo en Android para ver el anuncio.',
                  textAlign: TextAlign.center,
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth.floor();
                  final orientation = MediaQuery.orientationOf(context);

                  // Un ancho u orientación nuevos requieren otra solicitud.
                  return _AdSlot(
                    key: ValueKey((width, orientation)),
                    width: width,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _AdSlot extends StatefulWidget {
  const _AdSlot({required super.key, required this.width});

  final int width;

  @override
  State<_AdSlot> createState() => _AdSlotState();
}

class _AdSlotState extends State<_AdSlot> {
  static const _testAdUnitId = 'ca-app-pub-3940256099942544/9214589741';

  BannerAd? _banner;
  AdSize? _loadedSize;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    BannerAd? banner;
    try {
      await MobileAds.instance.initialize();
      if (!mounted) return;

      banner = BannerAd(
        adUnitId: _testAdUnitId,
        size: AdSize.getCurrentOrientationInlineAdaptiveBannerAdSize(
          widget.width,
        ),
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) => unawaited(_onAdLoaded(ad as BannerAd)),
          onAdFailedToLoad: (ad, error) => _onLoadFailed(ad, error),
        ),
      );
      _banner = banner;
      await banner.load();
    } catch (error) {
      _onLoadFailed(banner, error);
    }
  }

  Future<void> _onAdLoaded(BannerAd banner) async {
    if (!mounted || !identical(banner, _banner)) return;

    try {
      final size = await banner.getPlatformAdSize();
      if (!mounted || !identical(banner, _banner)) return;

      if (size == null || size.height <= 0) {
        _onLoadFailed(banner, 'El SDK no devolvió una altura válida.');
        return;
      }

      setState(() => _loadedSize = size);
    } catch (error) {
      _onLoadFailed(banner, error);
    }
  }

  void _onLoadFailed(Ad? ad, Object error) {
    if (!mounted || !identical(ad, _banner)) return;

    debugPrint('AdMob: $error');
    setState(() {
      _banner = null;
      _loadedSize = null;
      _failed = true;
    });
    if (ad != null) unawaited(ad.dispose());
  }

  void _retry() {
    setState(() => _failed = false);
    unawaited(_load());
  }

  @override
  void dispose() {
    final banner = _banner;
    _banner = null;
    if (banner != null) unawaited(banner.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banner;
    final size = _loadedSize;

    if (banner != null && size != null) {
      return Center(
        child: SizedBox(
          width: widget.width.toDouble(),
          height: size.height.toDouble(),
          child: AdWidget(ad: banner),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: _failed
          ? Column(
              children: [
                const Text(
                  'No se pudo cargar el anuncio.',
                  textAlign: TextAlign.center,
                ),
                TextButton(onPressed: _retry, child: const Text('Reintentar')),
              ],
            )
          : const Column(
              children: [
                SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(height: 8),
                Text('Cargando anuncio…'),
              ],
            ),
    );
  }
}
