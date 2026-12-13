import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/export/domain/export_csv.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

/// The rows of a CSV file, without the byte order mark.
List<String> lines(String csv) {
  expect(csv, startsWith('﻿'));
  expect(csv, endsWith('\r\n'));
  return csv.substring(1, csv.length - 2).split('\r\n');
}

void main() {
  group('field', () {
    test('leaves plain text alone and writes null or empty as an empty field', () {
      expect(ExportCsv.field('Passport'), 'Passport');
      expect(ExportCsv.field(null), '');
      expect(ExportCsv.field(''), '');
    });

    test('quotes commas, quotes and line breaks, doubling inner quotes', () {
      expect(ExportCsv.field('Dubai, UAE'), '"Dubai, UAE"');
      expect(ExportCsv.field('The "blue" folder'), '"The ""blue"" folder"');
      expect(ExportCsv.field('Line one\nLine two'), '"Line one\nLine two"');
    });

    test('keeps text that looks like a formula as text', () {
      expect(ExportCsv.field('=HYPERLINK("x")'), '"\'=HYPERLINK(""x"")"');
      expect(ExportCsv.field('+971 50'), "'+971 50");
      expect(ExportCsv.field('-5'), "'-5");
      expect(ExportCsv.field('@me'), "'@me");
    });
  });

  test('documents: a header, then one row each, by expiry with no expiry last', () {
    final csv = ExportCsv.items([
      const Item(id: 'b', title: 'Old receipt', category: ItemCategory.warranty),
      Item(
        id: 'a',
        title: 'Passport',
        category: ItemCategory.identity,
        docType: 'passport',
        issuedOn: DateTime(2017, 4, 27),
        expiresOn: DateTime(2027, 4, 26),
        originalLocation: 'Bedroom drawer, top',
        notes: 'Renew at the embassy',
        reminderOffsetsDays: [90, 30],
      ),
    ]);

    expect(lines(csv), [
      'id,title,category,doc_type,issued_on,expires_on,original_location,notes,reminder_days_before,status',
      'a,Passport,identity,passport,2017-04-27,2027-04-26,"Bedroom drawer, top",Renew at the embassy,90;30,active',
      'b,Old receipt,warranty,,,,,,60;30;7,active',
    ]);
  });

  test("subscriptions: amounts in each currency's own decimals, next renewal first", () {
    final csv = ExportCsv.subscriptions([
      Subscription(
        id: 'n',
        name: 'Netflix',
        amountMinor: 5600,
        currency: 'AED',
        nextRenewalOn: DateTime(2026, 12, 20),
        subscribedVia: SubscribedVia.appStore,
        paymentLabel: 'Visa ending 4821',
        startedOn: DateTime(2024, 3),
      ),
      Subscription(
        id: 'j',
        name: 'Nikkei',
        amountMinor: 4900,
        currency: 'JPY',
        nextRenewalOn: DateTime(2026, 12, 14),
        billingCycle: BillingCycle.yearly,
        isTrial: true,
        trialEndsOn: DateTime(2026, 12, 14),
      ),
      Subscription(
        id: 'k',
        name: 'Gym',
        amountMinor: 12500,
        currency: 'KWD',
        nextRenewalOn: DateTime(2027, 1, 2),
        status: SubscriptionStatus.cancelled,
        cancelSteps: 'Call them, then email',
      ),
    ]);

    expect(lines(csv), [
      ExportCsv.subscriptionColumns.join(','),
      'j,Nikkei,4900,JPY,yearly,,2026-12-14,other,,true,2026-12-14,,3,,,active',
      'n,Netflix,56.00,AED,monthly,,2026-12-20,app_store,Visa ending 4821,false,,2024-03-01,3,,,active',
      'k,Gym,12.500,KWD,monthly,,2027-01-02,other,,false,,,3,,"Call them, then email",cancelled',
    ]);
  });

  test('with nothing tracked, each file is just its header', () {
    expect(lines(ExportCsv.items([])), [ExportCsv.itemColumns.join(',')]);
    expect(lines(ExportCsv.subscriptions([])), [ExportCsv.subscriptionColumns.join(',')]);
  });
}
