import 'package:alu_connect/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('enumFromName', () {
    test('maps a stored name back to its enum value', () {
      expect(
        enumFromName(UserRole.values, 'founder', UserRole.student),
        UserRole.founder,
      );
    });

    test('falls back when the name is unknown or null', () {
      expect(
        enumFromName(
          ApplicationStatus.values,
          'bogus',
          ApplicationStatus.applied,
        ),
        ApplicationStatus.applied,
      );
      expect(
        enumFromName(LocationType.values, null, LocationType.remote),
        LocationType.remote,
      );
    });
  });

  group('labels', () {
    test('application status labels are human readable', () {
      expect(ApplicationStatus.underReview.label, 'Under Review');
      expect(ApplicationStatus.shortlisted.label, 'Shortlisted');
    });

    test('verification status exposes a label and colors', () {
      expect(VerificationStatus.verified.label, 'Verified');
      expect(VerificationStatus.verified.color, isNotNull);
      expect(VerificationStatus.pending.softColor, isNotNull);
    });
  });
}
