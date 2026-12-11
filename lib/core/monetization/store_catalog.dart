/// Central SKU registry and locale-aware price resolver for Google Play Billing
/// and Apple App Store Connect (170+ countries).
///
/// Once `in_app_purchase` is wired, populate [liveStorePrices] from
/// `ProductDetails.price` so every country automatically renders its native
/// currency (USD, EUR, JPY, GBP, KRW, IDR, etc.).
class StoreCatalog {
  static const String skuStarterSatchel = 'dvs_starter_satchel';
  static const String skuCollectorEdition = 'dvs_collector_edition';
  static const String skuSilenceAtelier = 'dvs_silence_atelier';
  static const String skuMindPortrait = 'dvs_mind_portrait';
  static const String skuMindPortraitReissue = 'dvs_mind_portrait_reissue';
  static const String skuThemeStandard = 'dvs_theme_standard';
  static const String skuThemeMasterwork = 'dvs_theme_masterwork';
  static const String skuAtelierMasterCollection = 'dvs_atelier_master_themes';
  static const String skuFolioStandard = 'dvs_folio_standard';
  static const String skuFolioMaster = 'dvs_folio_master';
  static const String skuAcousticChamber = 'dvs_acoustic_chamber';
  static const String skuAmbientRain = 'dvs_ambient_rain';
  static const String skuAmbientHearth = 'dvs_ambient_hearth';
  static const String skuAmbientNocturne = 'dvs_ambient_nocturne';
  static const String skuAmbientWind = 'dvs_ambient_wind';
  static const String skuAmbientStream = 'dvs_ambient_stream';
  static const String skuAmbientLibrary = 'dvs_ambient_library';
  static const String skuAmbientClocktower = 'dvs_ambient_clocktower';
  static const String skuAmbientHarbor = 'dvs_ambient_harbor';
  static const String skuAmbientThunder = 'dvs_ambient_thunder';
  static const String skuAmbientBells = 'dvs_ambient_bells';
  static const String skuWaxFramePack = 'dvs_wax_frame_pack';
  static const String skuInsightPouchSmall = 'dvs_insight_pouch_150';
  static const String skuInsightPouchLarge = 'dvs_insight_pouch_500';
  static const String skuInsightChestLarge = 'dvs_insight_chest_1200';
  static const String skuStreakShieldPack = 'dvs_streak_shield_3';
  static const String skuHintLedgerPack = 'dvs_hint_ledger_5';

  /// Live formatted prices populated by platform billing (empty until SDK init).
  static final Map<String, String> liveStorePrices = <String, String>{};

  static const Map<
    String,
    ({String idr, String usd, String shortIdr, String shortUsd})
  >
  _fallbackPrices = {
    skuStarterSatchel: (
      idr: 'IDR 19.000',
      usd: '\$1.49',
      shortIdr: 'IDR 19K',
      shortUsd: '\$1.49',
    ),
    skuCollectorEdition: (
      idr: 'IDR 119.000',
      usd: '\$7.99',
      shortIdr: 'IDR 119K',
      shortUsd: '\$7.99',
    ),
    skuSilenceAtelier: (
      idr: 'IDR 49.000',
      usd: '\$3.49',
      shortIdr: 'IDR 49K',
      shortUsd: '\$3.49',
    ),
    skuMindPortrait: (
      idr: 'IDR 35.000',
      usd: '\$2.49',
      shortIdr: 'IDR 35K',
      shortUsd: '\$2.49',
    ),
    skuMindPortraitReissue: (
      idr: 'IDR 15.000',
      usd: '\$0.99',
      shortIdr: 'IDR 15K',
      shortUsd: '\$0.99',
    ),
    skuThemeStandard: (
      idr: 'IDR 15.000',
      usd: '\$0.99',
      shortIdr: 'IDR 15K',
      shortUsd: '\$0.99',
    ),
    skuThemeMasterwork: (
      idr: 'IDR 29.000',
      usd: '\$1.99',
      shortIdr: 'IDR 29K',
      shortUsd: '\$1.99',
    ),
    skuAtelierMasterCollection: (
      idr: 'IDR 79.000',
      usd: '\$4.99',
      shortIdr: 'IDR 79K',
      shortUsd: '\$4.99',
    ),
    skuFolioStandard: (
      idr: 'IDR 29.000',
      usd: '\$1.99',
      shortIdr: 'IDR 29K',
      shortUsd: '\$1.99',
    ),
    skuFolioMaster: (
      idr: 'IDR 39.000',
      usd: '\$2.99',
      shortIdr: 'IDR 39K',
      shortUsd: '\$2.99',
    ),
    skuAcousticChamber: (
      idr: 'IDR 99.000',
      usd: '\$6.99',
      shortIdr: 'IDR 99K',
      shortUsd: '\$6.99',
    ),
    skuAmbientRain: (
      idr: 'IDR 15.000',
      usd: '\$0.99',
      shortIdr: 'IDR 15K',
      shortUsd: '\$0.99',
    ),
    skuAmbientWind: (
      idr: 'IDR 15.000',
      usd: '\$0.99',
      shortIdr: 'IDR 15K',
      shortUsd: '\$0.99',
    ),
    skuAmbientStream: (
      idr: 'IDR 15.000',
      usd: '\$0.99',
      shortIdr: 'IDR 15K',
      shortUsd: '\$0.99',
    ),
    skuAmbientHearth: (
      idr: 'IDR 19.000',
      usd: '\$1.29',
      shortIdr: 'IDR 19K',
      shortUsd: '\$1.29',
    ),
    skuAmbientLibrary: (
      idr: 'IDR 19.000',
      usd: '\$1.29',
      shortIdr: 'IDR 19K',
      shortUsd: '\$1.29',
    ),
    skuAmbientClocktower: (
      idr: 'IDR 19.000',
      usd: '\$1.29',
      shortIdr: 'IDR 19K',
      shortUsd: '\$1.29',
    ),
    skuAmbientHarbor: (
      idr: 'IDR 19.000',
      usd: '\$1.29',
      shortIdr: 'IDR 19K',
      shortUsd: '\$1.29',
    ),
    skuAmbientNocturne: (
      idr: 'IDR 25.000',
      usd: '\$1.49',
      shortIdr: 'IDR 25K',
      shortUsd: '\$1.49',
    ),
    skuAmbientThunder: (
      idr: 'IDR 25.000',
      usd: '\$1.49',
      shortIdr: 'IDR 25K',
      shortUsd: '\$1.49',
    ),
    skuAmbientBells: (
      idr: 'IDR 25.000',
      usd: '\$1.49',
      shortIdr: 'IDR 25K',
      shortUsd: '\$1.49',
    ),
    skuWaxFramePack: (
      idr: 'IDR 25.000',
      usd: '\$1.99',
      shortIdr: 'IDR 25K',
      shortUsd: '\$1.99',
    ),
    skuInsightPouchSmall: (
      idr: 'IDR 15.000',
      usd: '\$0.99',
      shortIdr: 'IDR 15K',
      shortUsd: '\$0.99',
    ),
    skuInsightPouchLarge: (
      idr: 'IDR 39.000',
      usd: '\$2.99',
      shortIdr: 'IDR 39K',
      shortUsd: '\$2.99',
    ),
    skuInsightChestLarge: (
      idr: 'IDR 79.000',
      usd: '\$5.99',
      shortIdr: 'IDR 79K',
      shortUsd: '\$5.99',
    ),
    skuStreakShieldPack: (
      idr: 'IDR 15.000',
      usd: '\$0.99',
      shortIdr: 'IDR 15K',
      shortUsd: '\$0.99',
    ),
    skuHintLedgerPack: (
      idr: 'IDR 15.000',
      usd: '\$0.99',
      shortIdr: 'IDR 15K',
      shortUsd: '\$0.99',
    ),
  };

  /// Returns live store-localized price when available, otherwise regional fallback.
  static String priceOf(String sku, {required bool isIndonesian}) {
    final live = liveStorePrices[sku];
    if (live != null && live.isNotEmpty) return live;
    final entry = _fallbackPrices[sku];
    if (entry == null) return isIndonesian ? 'IDR 19.000' : '\$1.49';
    return isIndonesian ? entry.idr : entry.usd;
  }

  /// Compact price badge for tight swatch cards (e.g. `$0.99` or `IDR 15K`).
  static String shortPriceOf(String sku, {required bool isIndonesian}) {
    final live = liveStorePrices[sku];
    if (live != null && live.isNotEmpty) return live;
    final entry = _fallbackPrices[sku];
    if (entry == null) return isIndonesian ? 'IDR 15K' : '\$0.99';
    return isIndonesian ? entry.shortIdr : entry.shortUsd;
  }
}
