import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:alu_connect/features/opportunities/opportunity_detail_screen.dart';
import 'package:alu_connect/providers/data_providers.dart';
import 'package:alu_connect/providers/session_providers.dart';
import 'package:alu_connect/models/app_user.dart';
import 'package:alu_connect/models/enums.dart';

import 'fakes/test_data.dart';

void main() {
  group('OpportunityDetailScreen', () {
    testWidgets('shows loading indicator', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            opportunityByIdProvider(
              'opp-1',
            ).overrideWith((ref) => const Stream.empty()),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/opportunity/opp-1',
              routes: [
                GoRoute(
                  path: '/opportunity/:id',
                  builder: (_, state) => OpportunityDetailScreen(
                    opportunityId: state.pathParameters['id'] ?? 'opp-1',
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows not-available when opp is null', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            opportunityByIdProvider(
              'opp-1',
            ).overrideWith((ref) => Stream.value(null)),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/opportunity/opp-1',
              routes: [
                GoRoute(
                  path: '/opportunity/:id',
                  builder: (_, state) => OpportunityDetailScreen(
                    opportunityId: state.pathParameters['id'] ?? 'opp-1',
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();
      expect(
        find.text('This opportunity is no longer available.'),
        findsOneWidget,
      );
    });

    testWidgets('shows opportunity details', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            opportunityByIdProvider(
              'opp-1',
            ).overrideWith((ref) => Stream.value(testOpportunity)),
            currentUserProvider.overrideWith((ref) => Stream.value(testUser)),
            myApplicationsProvider.overrideWith(
              (ref) => Stream.value(const []),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/opportunity/opp-1',
              routes: [
                GoRoute(
                  path: '/opportunity/:id',
                  builder: (_, state) => OpportunityDetailScreen(
                    opportunityId: state.pathParameters['id'] ?? 'opp-1',
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Flutter Developer'), findsOneWidget);
      expect(find.text('CampusTech'), findsOneWidget);
      expect(find.text('Engineering'), findsOneWidget);
      expect(find.text('Hybrid'), findsOneWidget);
    });

    testWidgets('shows Apply Now for student who has not applied', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            opportunityByIdProvider(
              'opp-1',
            ).overrideWith((ref) => Stream.value(testOpportunity)),
            currentUserProvider.overrideWith((ref) => Stream.value(testUser)),
            myApplicationsProvider.overrideWith(
              (ref) => Stream.value(const []),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/opportunity/opp-1',
              routes: [
                GoRoute(
                  path: '/opportunity/:id',
                  builder: (_, state) => OpportunityDetailScreen(
                    opportunityId: state.pathParameters['id'] ?? 'opp-1',
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Apply Now'), findsOneWidget);
    });

    testWidgets('shows disabled button when already applied', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            opportunityByIdProvider(
              'opp-1',
            ).overrideWith((ref) => Stream.value(testOpportunity)),
            currentUserProvider.overrideWith((ref) => Stream.value(testUser)),
            myApplicationsProvider.overrideWith(
              (ref) => Stream.value(testApplications),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/opportunity/opp-1',
              routes: [
                GoRoute(
                  path: '/opportunity/:id',
                  builder: (_, state) => OpportunityDetailScreen(
                    opportunityId: state.pathParameters['id'] ?? 'opp-1',
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump();
      expect(find.text('Application submitted'), findsOneWidget);
    });

    testWidgets('shows Edit and Applicants for owner', (tester) async {
      final founderUser = AppUser(
        uid: 'founder-1',
        name: 'Founder User',
        email: 'founder@example.com',
        role: UserRole.founder,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            opportunityByIdProvider(
              'opp-1',
            ).overrideWith((ref) => Stream.value(testOpportunity)),
            currentUserProvider.overrideWith(
              (ref) => Stream.value(founderUser),
            ),
            myApplicationsProvider.overrideWith(
              (ref) => Stream.value(const []),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/opportunity/opp-1',
              routes: [
                GoRoute(
                  path: '/opportunity/:id',
                  builder: (_, state) => OpportunityDetailScreen(
                    opportunityId: state.pathParameters['id'] ?? 'opp-1',
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Edit'), findsOneWidget);
      expect(find.textContaining('Applicants'), findsOneWidget);
    });
  });
}
