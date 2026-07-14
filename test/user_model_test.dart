import 'package:alu_connect/models/app_user.dart';
import 'package:alu_connect/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppUser.fromMap reads role, skills and bookmarks', () {
    final user = AppUser.fromMap('uid-1', {
      'name': 'Amina Hassan',
      'email': 'amina@alustudent.com',
      'role': 'student',
      'skills': ['Flutter', 'UX Research'],
      'savedOpportunityIds': ['opp-1', 'opp-2'],
    });

    expect(user.uid, 'uid-1');
    expect(user.name, 'Amina Hassan');
    expect(user.isStudent, isTrue);
    expect(user.skills, contains('Flutter'));
    expect(user.savedOpportunityIds.length, 2);
  });

  test('copyWith preserves untouched fields', () {
    const user = AppUser(
      uid: 'uid-1',
      name: 'Amina',
      email: 'amina@alustudent.com',
      role: UserRole.student,
      skills: ['Dart'],
    );

    final updated = user.copyWith(name: 'Amina H.');
    expect(updated.name, 'Amina H.');
    expect(updated.email, 'amina@alustudent.com');
    expect(updated.skills, ['Dart']);
  });
}
