import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:alu_connect/features/applications/applications_screen.dart';
import 'package:alu_connect/providers/data_providers.dart';

import 'fakes/test_data.dart';

void main() {
  group('ApplicationsScreen', () {
    testWidgets('shows loading indicator', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            myApplicationsProvider.overrideWith((ref) => const Stream.empty()),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) => const ApplicationsScreen(),
                ),
                GoRoute(
                  path: '/opportunity/:id',
                  builder: (_, _) => const Scaffold(body: Text('detail')),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows empty state when no applications', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            myApplicationsProvider.overrideWith(
              (ref) => Stream.value(const []),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) => const ApplicationsScreen(),
                ),
                GoRoute(
                  path: '/opportunity/:id',
                  builder: (_, _) => const Scaffold(body: Text('detail')),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Nothing here yet'), findsOneWidget);
      expect(
        find.text(
          'Applications you submit will show up here so you can track them.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows application cards with status badges', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            myApplicationsProvider.overrideWith(
              (ref) => Stream.value(testApplications),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) => const ApplicationsScreen(),
                ),
                GoRoute(
                  path: '/opportunity/:id',
                  builder: (_, _) => const Scaffold(body: Text('detail')),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Flutter Developer'), findsOneWidget);
      expect(find.text('Social Media Manager'), findsOneWidget);
      expect(find.text('Backend Intern'), findsOneWidget);
    });

    testWidgets('filter tabs are visible', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            myApplicationsProvider.overrideWith(
              (ref) => Stream.value(testApplications),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) => const ApplicationsScreen(),
                ),
                GoRoute(
                  path: '/opportunity/:id',
                  builder: (_, _) => const Scaffold(body: Text('detail')),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('All'), findsOneWidget);
      expect(find.text('Applied'), findsOneWidget);
      expect(find.text('Interview'), findsOneWidget);
      expect(find.text('Accepted'), findsOneWidget);
    });

    testWidgets('filtering shows matching applications', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            myApplicationsProvider.overrideWith(
              (ref) => Stream.value(testApplications),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) => const ApplicationsScreen(),
                ),
                GoRoute(
                  path: '/opportunity/:id',
                  builder: (_, _) => const Scaffold(body: Text('detail')),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.tap(find.text('All').first);
      await tester.pump();

      expect(find.text('Flutter Developer'), findsOneWidget);
      expect(find.text('Social Media Manager'), findsOneWidget);
      expect(find.text('Backend Intern'), findsOneWidget);
    });
  });
}
