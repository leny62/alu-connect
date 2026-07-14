import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:alu_connect/features/opportunities/explore_screen.dart';
import 'package:alu_connect/providers/data_providers.dart';

import 'fakes/test_data.dart';

void main() {
  group('ExploreScreen', () {
    testWidgets('shows search field and category filters', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            searchResultsProvider(
              '',
            ).overrideWith((ref) => Stream.value(testOpportunities)),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const ExploreScreen()),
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
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Engineering'), findsOneWidget);
      expect(find.text('Marketing'), findsOneWidget);
    });

    testWidgets('displays opportunity cards', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            searchResultsProvider(
              '',
            ).overrideWith((ref) => Stream.value(testOpportunities)),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const ExploreScreen()),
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
    });

    testWidgets('shows empty state when no results', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            searchResultsProvider(
              '',
            ).overrideWith((ref) => Stream.value(const [])),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const ExploreScreen()),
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
      expect(find.text('No matches yet'), findsOneWidget);
    });

    testWidgets('shows loading indicator', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            searchResultsProvider(
              '',
            ).overrideWith((ref) => const Stream.empty()),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const ExploreScreen()),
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

    testWidgets('filters by category when chip tapped', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            searchResultsProvider(
              '',
            ).overrideWith((ref) => Stream.value(testOpportunities)),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const ExploreScreen()),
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
      await tester.tap(find.text('Engineering'));
      await tester.pump();

      expect(find.text('Flutter Developer'), findsOneWidget);
      expect(find.text('Backend Intern'), findsOneWidget);
      expect(find.text('Social Media Manager'), findsNothing);
    });
  });
}
