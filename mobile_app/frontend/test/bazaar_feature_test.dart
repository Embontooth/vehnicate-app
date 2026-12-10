import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehnway/Pages/bazaar/data/bazaar_offers.dart';
import 'package:vehnway/Pages/bazaar/models/bazaar_offer.dart';
import 'package:vehnway/Pages/bazaar/widgets/offer_card.dart';
import 'package:vehnway/services/supabase/bazaar_service.dart';

void main() {
  const testOffer = BazaarOffer(
    id: 'service_geni_inspection',
    partnerUid: 'partner_service_geni',
    partnerName: 'Service Geni',
    tagline: 'Up to 10% off inspection + 5% off general service',
    description:
        'Get up to 10% off vehicle inspection and 5% off general service.',
    category: 'Vehicle Health',
    redeemUrl: 'https://inspection.servicegeni.in',
    previewUrl: 'https://inspection.servicegeni.in',
    priceEllar: 14,
    inspectionDiscountPercent: 10,
    generalServiceDiscountPercent: 5,
    accentColorValue: 0xFF1A73E8,
  );

  group('BazaarService ledger comment parsing', () {
    test('parses offer id from tagged ledger comment', () {
      expect(
        BazaarService.parseOfferIdFromComment(
          'bazaar:service_geni_inspection | Service Geni - 10% off',
        ),
        'service_geni_inspection',
      );
      expect(
        BazaarService.parseOfferIdFromComment('bazaar:service_geni_inspection'),
        'service_geni_inspection',
      );
    });

    test('returns null for non-bazaar or empty comments', () {
      expect(BazaarService.parseOfferIdFromComment(null), isNull);
      expect(
        BazaarService.parseOfferIdFromComment('Discovery reward (frozen)'),
        isNull,
      );
      expect(BazaarService.parseOfferIdFromComment('bazaar:   '), isNull);
    });

    test('parses the spend amount from a purchase ledger comment', () {
      expect(
        BazaarService.parseSpentEllarsFromComment(
          'bazaar:service_geni_inspection | Service Geni; spend=7',
        ),
        7,
      );
      expect(BazaarService.parseSpentEllarsFromComment('bazaar:offer'), isNull);
    });

    test('Service Geni discounts scale proportionally with ellar spend', () {
      expect(kBazaarOffers, isNotEmpty);
      final serviceGeni = kBazaarOffers.first;
      expect(serviceGeni.partnerName, 'Service Geni');
      expect(serviceGeni.partnerUid, 'partner_service_geni');
      expect(serviceGeni.priceEllar, 14);
      expect(
        serviceGeni.discountSummaryFor(7),
        '5% off vehicle inspection + 2.5% off general service',
      );
      expect(
        serviceGeni.discountSummaryFor(1),
        '0.71% off vehicle inspection + 0.36% off general service',
      );
      expect(
        serviceGeni.discountSummaryFor(14),
        '10% off vehicle inspection + 5% off general service',
      );
      expect(serviceGeni.description, contains('10% off vehicle inspection'));
      expect(serviceGeni.description, contains('5% off general service'));
      expect(serviceGeni.redeemUrl, 'https://inspection.servicegeni.in');
      expect(serviceGeni.partnerPageUrl, 'https://inspection.servicegeni.in');
    });
  });

  group('OfferCard widget states', () {
    testWidgets(
      'lets a user with fewer than 14 ellars choose a proportional discount',
      (tester) async {
        var bought = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: OfferCard(
                  offer: testOffer,
                  userLiquidEllar: 4,
                  isPurchased: false,
                  onBuy: () => bought = true,
                ),
              ),
            ),
          ),
        );

        expect(find.text('View partner page & offers'), findsOneWidget);
        expect(find.text('Choose Ellars'), findsOneWidget);
        expect(find.text('Redeem Discount'), findsNothing);

        await tester.tap(find.text('Choose Ellars'));
        await tester.pump();
        expect(bought, isTrue);
      },
    );

    testWidgets('lets a user with 14 ellars select the maximum discount', (
      tester,
    ) async {
      var bought = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: OfferCard(
                offer: testOffer,
                userLiquidEllar: 14,
                isPurchased: false,
                onBuy: () => bought = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('View partner page & offers'), findsOneWidget);
      expect(find.text('Choose Ellars'), findsOneWidget);
      expect(find.textContaining('Need '), findsNothing);
      expect(find.text('Redeem Discount'), findsNothing);

      await tester.tap(find.text('Choose Ellars'));
      await tester.pump();
      expect(bought, isTrue);
    });

    testWidgets(
      'shows Unlocked badge, Redeem Discount button, and supports hold-to-refund in test mode',
      (tester) async {
        var refunded = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: OfferCard(
                  offer: testOffer,
                  userLiquidEllar: 0,
                  isPurchased: true,
                  purchasedEllarAmount: 7,
                  onDebugRefund: () => refunded = true,
                ),
              ),
            ),
          ),
        );

        expect(find.text('Unlocked'), findsOneWidget);
        expect(find.text('Redeem Discount'), findsOneWidget);
        expect(
          find.textContaining(
            'Your unlocked discount: 5% off vehicle inspection + 2.5% off general service',
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            'Test mode: Hold Redeem Discount to refund 7 ellars & re-buy.',
          ),
          findsOneWidget,
        );
        expect(find.text('View partner page & offers'), findsNothing);
        expect(find.text('Choose Ellars'), findsNothing);

        await tester.longPress(find.text('Redeem Discount'));
        await tester.pump();
        expect(refunded, isTrue);
      },
    );
  });
}
