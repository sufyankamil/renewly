import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

import 'due_items.dart';

/// A document expiring [inDays] after [testToday], or without an expiry date.
Item doc(
  String title, {
  int? inDays,
  ItemCategory category = ItemCategory.identity,
  String? notes,
  String? originalLocation,
  DateTime? issuedOn,
}) => Item(
  id: title.toLowerCase().replaceAll(' ', '-'),
  title: title,
  category: category,
  notes: notes,
  originalLocation: originalLocation,
  issuedOn: issuedOn,
  expiresOn: inDays == null ? null : testToday.add(Duration(days: inDays)),
);

/// A monthly subscription renewing [inDays] after [testToday].
Subscription subscriptionDue(String name, {required int inDays, String? paymentLabel}) =>
    Subscription(
      id: name.toLowerCase(),
      name: name,
      amountMinor: 1000,
      currency: 'AED',
      nextRenewalOn: testToday.add(Duration(days: inDays)),
      paymentLabel: paymentLabel,
    );
