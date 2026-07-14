import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:alu_connect/features/home/home_screen.dart';
import 'package:alu_connect/providers/data_providers.dart';
import 'package:alu_connect/providers/session_providers.dart';

import 'fakes/test_data.dart';

void main() {
  group('HomeScreen', () {
    testWidgets('shows greeting with user name', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserProvider.overrideWith((ref) => Stream.value(testUser)),
            openOpportunitiesProvider.overrideWith(
              (ref) => Stream.value(testOpportunities),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
                GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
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
      expect(find.textContaining('Hello, Amina'), findsOneWidget);
      expect(find.text('Find meaningful ways to contribute.'), findsOneWidget);
    });

    testWidgets('shows empty state when no opportunities', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserProvider.overrideWith((ref) => Stream.value(testUser)),
            openOpportunitiesProvider.overrideWith(
              (ref) => Stream.value(const []),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
                GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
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
      expect(
        find.text(
          'New opportunities will appear here as verified startups post them.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows recent opportunities', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserProvider.overrideWith((ref) => Stream.value(testUser)),
            openOpportunitiesProvider.overrideWith(
              (ref) => Stream.value(testOpportunities),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
                GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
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

    testWidgets('shows section headers', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserProvider.overrideWith((ref) => Stream.value(testUser)),
            openOpportunitiesProvider.overrideWith(
              (ref) => Stream.value(testOpportunities),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
                GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
                GoRoute(
                  path: '/opportunity/:id',
                  builder: (_, _) => const Scaffold(body: Text('detail')),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Recommended'), findsOneWidget);
      expect(find.text('Browse by category'), findsOneWidget);
      expect(find.text('Recent opportunities'), findsOneWidget);
    });

    testWidgets('shows bell icon', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserProvider.overrideWith((ref) => Stream.value(testUser)),
            openOpportunitiesProvider.overrideWith(
              (ref) => Stream.value(testOpportunities),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
                GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
                GoRoute(
                  path: '/opportunity/:id',
                  builder: (_, _) => const Scaffold(body: Text('detail')),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
    });
  });
}
