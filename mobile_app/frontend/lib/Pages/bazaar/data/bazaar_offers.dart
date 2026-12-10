// lib/Pages/bazaar/data/bazaar_offers.dart

import 'package:vehnway/Pages/bazaar/models/bazaar_offer.dart';

/// Central list of all active Bazaar partner offers.
/// Add new [BazaarOffer] entries here when onboarding new partners.
const List<BazaarOffer> kBazaarOffers = [
  BazaarOffer(
    id: 'service_geni_inspection',
    partnerUid: 'partner_service_geni',
    partnerName: 'Service Geni',
    tagline: 'Up to 10% off inspection + up to 5% off general service',
    description:
        'Get up to 10% off vehicle inspection and up to 5% off general service '
        'at a Service Geni certified centre. Choose a spend from 1 to 14 Liquid '
        'Ellars; both discounts scale proportionally. Available only to '
        'vehnWay users during the pilot in Chennai.',
    category: 'Vehicle Health',
    redeemUrl: 'https://inspection.servicegeni.in',
    previewUrl: 'https://inspection.servicegeni.in',
    priceEllar: 14,
    inspectionDiscountPercent: 10,
    generalServiceDiscountPercent: 5,
    // logoAsset: 'assets/logos/service_geni.png',  // uncomment once asset is added
    accentColorValue: 0xFF1A73E8,
  ),
];
