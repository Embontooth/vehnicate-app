// lib/Pages/bazaar/models/bazaar_offer.dart

class BazaarOffer {
  final String id;
  final String partnerUid;
  final String partnerName;
  final String tagline;
  final String description;
  final String category;
  final String redeemUrl;
  final String? previewUrl;
  final int priceEllar;
  final double inspectionDiscountPercent;
  final double generalServiceDiscountPercent;

  /// Relative URL/asset path to the partner logo, e.g. 'assets/logos/service_geni.png'.
  /// Set to null if no logo asset is available yet.
  final String? logoAsset;

  /// Colour used as an accent behind the logo / card highlight (hex-style int).
  final int accentColorValue;

  const BazaarOffer({
    required this.id,
    required this.partnerUid,
    required this.partnerName,
    required this.tagline,
    required this.description,
    required this.category,
    required this.redeemUrl,
    required this.priceEllar,
    this.inspectionDiscountPercent = 0,
    this.generalServiceDiscountPercent = 0,
    this.previewUrl,
    this.logoAsset,
    this.accentColorValue = 0xFF555FDB,
  });

  String get partnerPageUrl => previewUrl ?? redeemUrl;

  double inspectionDiscountFor(int ellarAmount) =>
      _scaledDiscount(inspectionDiscountPercent, ellarAmount);

  double generalServiceDiscountFor(int ellarAmount) =>
      _scaledDiscount(generalServiceDiscountPercent, ellarAmount);

  String discountSummaryFor(int ellarAmount) =>
      '${_formatPercent(inspectionDiscountFor(ellarAmount))} off vehicle '
      'inspection + '
      '${_formatPercent(generalServiceDiscountFor(ellarAmount))} off general '
      'service';

  double _scaledDiscount(double maximumPercent, int ellarAmount) {
    if (priceEllar <= 0) {
      throw StateError('Offer price must be greater than zero.');
    }
    if (ellarAmount < 0 || ellarAmount > priceEllar) {
      throw RangeError.range(ellarAmount, 0, priceEllar, 'ellarAmount');
    }
    return maximumPercent * ellarAmount / priceEllar;
  }

  String _formatPercent(double percent) {
    var value = percent.toStringAsFixed(2);
    while (value.contains('.') && value.endsWith('0')) {
      value = value.substring(0, value.length - 1);
    }
    if (value.endsWith('.')) {
      value = value.substring(0, value.length - 1);
    }
    return '$value%';
  }
}
