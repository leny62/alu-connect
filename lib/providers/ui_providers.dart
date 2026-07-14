import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/enums.dart';

class ShellIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final shellIndexProvider = NotifierProvider<ShellIndexNotifier, int>(
  ShellIndexNotifier.new,
);

class ExploreCategoryNotifier extends Notifier<OppCategory?> {
  @override
  OppCategory? build() => null;

  void set(OppCategory? category) => state = category;
}

final exploreCategoryProvider =
    NotifierProvider<ExploreCategoryNotifier, OppCategory?>(
      ExploreCategoryNotifier.new,
    );
