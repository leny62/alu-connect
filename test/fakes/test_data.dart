import 'package:alu_connect/models/app_user.dart';
import 'package:alu_connect/models/application.dart';
import 'package:alu_connect/models/enums.dart';
import 'package:alu_connect/models/opportunity.dart';

const testUid = 'student-1';
const testOrgId = 'org-1';

final testUser = AppUser(
  uid: testUid,
  name: 'Amina Hassan',
  email: 'amina@alustudent.com',
  role: UserRole.student,
  photoUrl: 'https://example.com/avatar.jpg',
  headline: 'CS student',
  campus: 'ALU Rwanda',
  skills: ['Flutter', 'UX Research'],
  savedOpportunityIds: const [],
  createdAt: DateTime(2026, 6, 1),
);

final testOpportunity = Opportunity(
  id: 'opp-1',
  orgId: testOrgId,
  orgName: 'CampusTech',
  title: 'Flutter Developer',
  category: OppCategory.engineering,
  description: 'Build mobile experiences for our campus marketplace product.',
  commitment: '10 hours/week',
  locationType: LocationType.hybrid,
  status: OpportunityStatus.open,
  postedBy: 'founder-1',
  skillsRequired: ['Flutter', 'Firebase', 'UI/UX'],
  tags: ['mobile', 'frontend'],
  applicantCount: 3,
  createdAt: DateTime(2026, 7, 10),
);

final testOpportunities = <Opportunity>[
  testOpportunity,
  Opportunity(
    id: 'opp-2',
    orgId: 'org-2',
    orgName: 'ALU Creatives',
    title: 'Social Media Manager',
    category: OppCategory.marketing,
    description: 'Grow our presence across Instagram and X.',
    commitment: '5 hours/week',
    locationType: LocationType.remote,
    status: OpportunityStatus.open,
    postedBy: 'founder-2',
    skillsRequired: ['Content strategy', 'Canva'],
    tags: ['marketing', 'social media'],
    applicantCount: 5,
    createdAt: DateTime(2026, 7, 5),
  ),
  Opportunity(
    id: 'opp-3',
    orgId: testOrgId,
    orgName: 'CampusTech',
    title: 'Backend Intern',
    category: OppCategory.engineering,
    description: 'Work on our Node.js API.',
    commitment: '15 hours/week',
    locationType: LocationType.onCampus,
    status: OpportunityStatus.open,
    postedBy: 'founder-1',
    skillsRequired: ['Node.js', 'MongoDB'],
    tags: ['backend'],
    applicantCount: 1,
    createdAt: DateTime(2026, 6, 28),
  ),
];

final testApplications = <Application>[
  Application(
    id: 'app-0',
    opportunityId: 'opp-1',
    opportunityTitle: 'Flutter Developer',
    orgId: testOrgId,
    orgName: 'CampusTech',
    studentUid: testUid,
    studentName: 'Amina Hassan',
    status: ApplicationStatus.applied,
    createdAt: DateTime(2026, 7, 12),
  ),
  Application(
    id: 'app-1',
    opportunityId: 'opp-2',
    opportunityTitle: 'Social Media Manager',
    orgId: 'org-2',
    orgName: 'ALU Creatives',
    studentUid: testUid,
    studentName: 'Amina Hassan',
    status: ApplicationStatus.applied,
    createdAt: DateTime(2026, 7, 11),
  ),
  Application(
    id: 'app-2',
    opportunityId: 'opp-3',
    opportunityTitle: 'Backend Intern',
    orgId: testOrgId,
    orgName: 'CampusTech',
    studentUid: testUid,
    studentName: 'Amina Hassan',
    status: ApplicationStatus.underReview,
    createdAt: DateTime(2026, 7, 8),
  ),
];
