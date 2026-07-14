import 'package:alu_connect/models/app_user.dart';
import 'package:alu_connect/models/application.dart';
import 'package:alu_connect/models/enums.dart';
import 'package:alu_connect/models/opportunity.dart';
import 'package:alu_connect/models/organization.dart';
import 'package:alu_connect/services/application_repository.dart';
import 'package:alu_connect/services/opportunity_repository.dart';
import 'package:alu_connect/services/organization_repository.dart';
import 'package:alu_connect/services/user_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore firestore;

  setUp(() {
    firestore = FakeFirebaseFirestore();
  });

  group('UserRepository', () {
    test('creates and reads a user', () async {
      final repo = UserRepository(firestore);
      const user = AppUser(
        uid: 'uid-1',
        name: 'Test User',
        email: 'test@example.com',
        role: UserRole.student,
      );

      await repo.createUser(user);
      final result = await repo.getUser('uid-1');

      expect(result, isNotNull);
      expect(result!.name, 'Test User');
      expect(result.email, 'test@example.com');
      expect(result.role, UserRole.student);
    });

    test('watchUser emits user profile', () async {
      final repo = UserRepository(firestore);
      const user = AppUser(
        uid: 'uid-1',
        name: 'Stream User',
        email: 'stream@example.com',
        role: UserRole.student,
      );

      await repo.createUser(user);

      final stream = repo.watchUser('uid-1');
      final emitted = await stream.first;

      expect(emitted, isNotNull);
      expect(emitted!.name, 'Stream User');
    });

    test('updateProfile modifies fields', () async {
      final repo = UserRepository(firestore);
      const user = AppUser(
        uid: 'uid-1',
        name: 'Original',
        email: 'original@example.com',
        role: UserRole.student,
      );

      await repo.createUser(user);
      await repo.updateProfile('uid-1', {'name': 'Updated', 'bio': 'New bio'});

      final result = await repo.getUser('uid-1');
      expect(result!.name, 'Updated');
      expect(result.bio, 'New bio');
    });

    test('toggleBookmark adds and removes bookmark', () async {
      final repo = UserRepository(firestore);
      const user = AppUser(
        uid: 'uid-1',
        name: 'Bookmark User',
        email: 'bm@example.com',
        role: UserRole.student,
      );
      await repo.createUser(user);

      await repo.toggleBookmark('uid-1', 'opp-1', true);
      var result = await repo.getUser('uid-1');
      expect(result!.savedOpportunityIds, contains('opp-1'));

      await repo.toggleBookmark('uid-1', 'opp-1', false);
      result = await repo.getUser('uid-1');
      expect(result!.savedOpportunityIds, isNot(contains('opp-1')));
    });
  });

  group('OpportunityRepository', () {
    test('creates an opportunity and watches it', () async {
      final repo = OpportunityRepository(firestore);
      final opp = Opportunity(
        id: '',
        orgId: 'org-1',
        orgName: 'TestOrg',
        title: 'Test Role',
        category: OppCategory.engineering,
        description: 'A test opportunity.',
        commitment: '5 hours/week',
        locationType: LocationType.remote,
        status: OpportunityStatus.open,
        postedBy: 'founder-1',
      );

      final id = await repo.create(opp);
      expect(id, isNotEmpty);

      final stream = repo.watchOne(id);
      final emitted = await stream.first;
      expect(emitted, isNotNull);
      expect(emitted!.title, 'Test Role');
    });

    test('watchOpen emits only open opportunities', () async {
      final repo = OpportunityRepository(firestore);
      await repo.create(
        Opportunity(
          id: '',
          orgId: 'org-1',
          orgName: 'Org',
          title: 'Open Role',
          category: OppCategory.engineering,
          description: 'Desc.',
          commitment: '5h/w',
          locationType: LocationType.remote,
          status: OpportunityStatus.open,
          postedBy: 'f-1',
        ),
      );
      await repo.create(
        Opportunity(
          id: '',
          orgId: 'org-2',
          orgName: 'Org2',
          title: 'Closed Role',
          category: OppCategory.design,
          description: 'Desc.',
          commitment: '3h/w',
          locationType: LocationType.onCampus,
          status: OpportunityStatus.closed,
          postedBy: 'f-2',
        ),
      );

      final stream = repo.watchOpen();
      final items = await stream.first;

      expect(items.length, 1);
      expect(items.first.title, 'Open Role');
    });

    test('incrementApplicants updates count', () async {
      final repo = OpportunityRepository(firestore);
      final id = await repo.create(
        Opportunity(
          id: '',
          orgId: 'org-1',
          orgName: 'Org',
          title: 'Role',
          category: OppCategory.engineering,
          description: 'Desc.',
          commitment: '5h/w',
          locationType: LocationType.remote,
          status: OpportunityStatus.open,
          postedBy: 'f-1',
        ),
      );

      await repo.incrementApplicants(id, 1);
      await repo.incrementApplicants(id, 2);

      final stream = repo.watchOne(id);
      final updated = await stream.first;
      expect(updated!.applicantCount, 3);
    });
  });

  group('ApplicationRepository', () {
    test('creates application and detects duplicate', () async {
      final repo = ApplicationRepository(firestore);
      await repo.create(
        Application(
          id: '',
          opportunityId: 'opp-1',
          opportunityTitle: 'Role',
          orgId: 'org-1',
          orgName: 'Org',
          studentUid: 'student-1',
          studentName: 'Student',
          status: ApplicationStatus.applied,
        ),
      );

      final hasApplied = await repo.hasApplied('opp-1', 'student-1');
      expect(hasApplied, isTrue);

      final hasNotApplied = await repo.hasApplied('opp-1', 'student-2');
      expect(hasNotApplied, isFalse);
    });

    test('setStatus updates application status', () async {
      final repo = ApplicationRepository(firestore);

      final ref = await firestore.collection('applications').add({
        'opportunityId': 'opp-1',
        'studentUid': 'student-1',
        'status': ApplicationStatus.applied.name,
        'orgId': 'org-1',
        'orgName': 'Org',
        'studentName': 'Student',
        'opportunityTitle': 'Role',
      });

      await repo.setStatus(ref.id, ApplicationStatus.shortlisted);

      final doc = await firestore.collection('applications').doc(ref.id).get();
      expect(doc.data()!['status'], 'shortlisted');
    });

    test('watchByStudent streams matching applications', () async {
      final repo = ApplicationRepository(firestore);
      await firestore.collection('applications').add({
        'opportunityId': 'opp-1',
        'studentUid': 'student-1',
        'status': 'applied',
        'orgId': 'org-1',
        'orgName': 'Org',
        'studentName': 'Student A',
        'opportunityTitle': 'Role A',
      });
      await firestore.collection('applications').add({
        'opportunityId': 'opp-2',
        'studentUid': 'student-2',
        'status': 'applied',
        'orgId': 'org-2',
        'orgName': 'Org2',
        'studentName': 'Student B',
        'opportunityTitle': 'Role B',
      });

      final stream = repo.watchByStudent('student-1');
      final items = await stream.first;

      expect(items.length, 1);
      expect(items.first.studentUid, 'student-1');
    });
  });

  group('OrganizationRepository', () {
    test('creates and watches an organization', () async {
      final repo = OrganizationRepository(firestore);
      final org = Organization(
        id: '',
        ownerUid: 'founder-1',
        name: 'Test Startup',
        tagline: 'We build things',
        description: 'A test startup.',
        verificationStatus: VerificationStatus.pending,
      );

      final id = await repo.createOrganization(org);
      expect(id, isNotEmpty);

      final stream = repo.watchByOwner('founder-1');
      final emitted = await stream.first;
      expect(emitted, isNotNull);
      expect(emitted!.name, 'Test Startup');
    });

    test('watchByStatus filters by verification status', () async {
      final repo = OrganizationRepository(firestore);
      await repo.createOrganization(
        Organization(
          id: '',
          ownerUid: 'f-1',
          name: 'Pending Org',
          tagline: 'T',
          description: 'D',
          verificationStatus: VerificationStatus.pending,
        ),
      );
      await repo.createOrganization(
        Organization(
          id: '',
          ownerUid: 'f-2',
          name: 'Verified Org',
          tagline: 'T',
          description: 'D',
          verificationStatus: VerificationStatus.verified,
        ),
      );

      final pending = await repo
          .watchByStatus(VerificationStatus.pending)
          .first;
      expect(pending.length, 1);
      expect(pending.first.name, 'Pending Org');
    });

    test('setVerification updates status', () async {
      final repo = OrganizationRepository(firestore);
      final id = await repo.createOrganization(
        Organization(
          id: '',
          ownerUid: 'f-1',
          name: 'Test Org',
          tagline: 'T',
          description: 'D',
          verificationStatus: VerificationStatus.pending,
        ),
      );

      await repo.setVerification(
        id,
        VerificationStatus.verified,
        note: 'Approved',
      );

      final stream = repo.watchOne(id);
      final updated = await stream.first;
      expect(updated!.verificationStatus, VerificationStatus.verified);
      expect(updated.verificationNote, 'Approved');
    });
  });
}
