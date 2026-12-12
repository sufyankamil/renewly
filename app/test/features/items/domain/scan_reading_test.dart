import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/items/domain/scan_reading.dart';

void main() {
  final today = DateTime(2026, 12, 6);
  ScanReading read(String text) => ScanReader.read(text, today: today);

  group('passport', () {
    const passport = '''
UNITED KINGDOM OF GREAT BRITAIN AND NORTHERN IRELAND
PASSPORT / PASSEPORT
Type/Type P   Code/Code GBR   Passport No./Passeport No. 123456789
Surname/Nom
DOE
Given names/Prénoms
ALEX
Date of birth/Date de naissance
01 JAN /JAN 85
Date of issue/Date de délivrance
27 APR /AVR 17
Date of expiry/Date d'expiration
26 APR /AVR 27
P<GBRDOE<<ALEX<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
1234567897GBR8501012M2704263<<<<<<<<<<<<<<04
''';

    test('reads the kind and both dates, and skips the date of birth', () {
      final reading = read(passport);
      expect(reading.kind?.value, DocumentKind.passport);
      expect(reading.kind!.confident, isTrue);
      expect(reading.category?.value, ItemCategory.identity);
      expect(reading.issuedOn?.value, DateTime(2017, 4, 27));
      expect(reading.expiresOn?.value, DateTime(2027, 4, 26));
      expect(reading.issuedOn!.confident && reading.expiresOn!.confident, isTrue);
    });
  });

  test('Emirates ID with numeric dates and labels on the same line', () {
    final reading = read('''
UNITED ARAB EMIRATES
FEDERAL AUTHORITY FOR IDENTITY AND CITIZENSHIP
Resident Identity Card
ID Number 784-1990-1234567-1
Name: Alex Doe
Date of Birth: 01/01/1990
Issuing Date: 15/03/2024  Expiry Date: 14/03/2029
''');
    expect(reading.kind?.value, DocumentKind.nationalId);
    expect(reading.issuedOn?.value, DateTime(2024, 3, 15));
    expect(reading.expiresOn?.value, DateTime(2029, 3, 14));
  });

  test('"Emirates ID" wins over the generic identity card', () {
    expect(
      read('EMIRATES ID\nIDENTITY CARD\nExpiry Date 14/03/2029').kind?.value,
      DocumentKind.emiratesId,
    );
  });

  test('a receipt with a warranty is a warranty, dated by the purchase', () {
    final reading = read('''
SHARAF ELECTRONICS
TAX INVOICE
Invoice Date: 12-Aug-2026
Samsung fridge RT38          AED 2,499.00
VAT 5%                       AED   124.95
TOTAL                        AED 2,623.95
Paid by VISA ending 4821
2 year manufacturer warranty. Warranty until 12/08/2028
''');
    expect(reading.kind?.value, DocumentKind.warranty);
    expect(reading.category?.value, ItemCategory.warranty);
    expect(reading.issuedOn?.value, DateTime(2026, 8, 12));
    expect(reading.expiresOn?.value, DateTime(2028, 8, 12));
  });

  test('a plain receipt is dated by its only date', () {
    final reading = read('RECEIPT\n03/11/2026\nTOTAL AED 89.00');
    expect(reading.kind?.value, DocumentKind.receipt);
    expect(reading.issuedOn?.value, DateTime(2026, 11, 3));
    expect(reading.issuedOn!.confident, isTrue);
    expect(reading.expiresOn, isNull);
  });

  test('insurance policy with "valid from" and "valid to"', () {
    final reading = read('''
CERTIFICATE OF INSURANCE
Motor Insurance Policy
Period of insurance: Valid from 2026-01-10 Valid to 2027-01-09
''');
    expect(reading.kind?.value, DocumentKind.insurancePolicy);
    expect(reading.issuedOn?.value, DateTime(2026, 1, 10));
    expect(reading.expiresOn?.value, DateTime(2027, 1, 9));
  });

  test('month-first dates', () {
    final reading = read('Driving Licence\nIssued: March 3, 2022\nExpires: March 2, 2032');
    expect(reading.kind?.value, DocumentKind.drivingLicence);
    expect(reading.issuedOn?.value, DateTime(2022, 3, 3));
    expect(reading.expiresOn?.value, DateTime(2032, 3, 2));
  });

  group('unsure guesses are not confident', () {
    test('several unlabelled dates', () {
      final reading = read('Some letter\n04/01/2027\n09/06/2028\n01/02/2029');
      expect(reading.expiresOn?.confident ?? false, isFalse);
    });

    test('a lone unlabelled future date is a fair guess at the expiry', () {
      final reading = read('Membership card\n31/12/2027');
      expect(reading.expiresOn?.value, DateTime(2027, 12, 31));
      expect(reading.expiresOn!.confident, isTrue);
    });

    test('an unlabelled past date on something that is not a receipt', () {
      expect(read('Membership card\n01/01/2020').issuedOn?.confident ?? false, isFalse);
    });

    test('a weak hint alone, such as "VISA" on a card slip', () {
      final reading = read('Paid by VISA');
      expect(reading.kind?.confident ?? false, isFalse);
      expect(reading.isEmpty, isTrue);
    });

    test('nothing readable', () {
      expect(read('').isEmpty, isTrue);
      expect(read('lorem ipsum').kind, isNull);
    });
  });

  test('day first for ambiguous numeric dates, less sure', () {
    final reading = read('Expiry date 04/05/2027');
    expect(reading.expiresOn?.value, DateTime(2027, 5, 4));
    expect(reading.expiresOn!.confidence, lessThan(0.9));
    expect(reading.expiresOn!.confident, isTrue);
  });

  test('month first when the day cannot come first', () {
    expect(read('Expiry date 12/25/2027').expiresOn?.value, DateTime(2027, 12, 25));
  });

  test('ignores impossible dates', () {
    expect(read('Expiry date 31/02/2027').expiresOn, isNull);
  });

  test('an issue date after the expiry keeps the surer one', () {
    final reading = read('Expiry date 01/01/2027\n31/12/2026 issued later?');
    expect(reading.issuedOn == null || reading.expiresOn == null, isTrue);
  });

  group('document numbers', () {
    test('never become a guess', () {
      final reading = read('PASSPORT\nPassport No. N1234567\nExpiry 26 APR 2027');
      expect(reading.kind?.value, DocumentKind.passport);
      expect(reading.expiresOn?.value, DateTime(2027, 4, 26));
      // A reading has only a kind and dates: nothing copied from the text.
    });

    test('are removed from the text that is kept', () {
      final kept = ScanText.redact('''
PASSPORT
Passport No. N1234567
ID Number 784-1990-1234567-1
Card 4111 1111 1111 1111
Date of expiry 26 APR 2027
Samsung fridge RT38 warranty
P<GBRDOE<<ALEX<<<<<<<<<<<<<<<<<<<<<<<<
1234567897GBR8501012M2704263<<<<<<<<<<04
''');
      expect(kept, isNot(contains('N1234567')));
      expect(kept, isNot(contains('1234567')));
      expect(kept, isNot(contains('4111')));
      expect(kept, isNot(contains('<<')));
      expect(kept, contains('Passport No. •••'));
      expect(kept, contains('Date of expiry 26 APR 2027'));
      expect(kept, contains('Samsung fridge RT38 warranty'));
    });
  });
}
