import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/theme/app_icons.dart';
import 'package:penny/core/theme/category_tone.dart';
import 'package:penny/features/categories/data/category_suggestions.dart';
import 'package:penny/features/categories/data/default_categories.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/l10n/app_localizations.dart';

void main() {
  test('every default has its own id, an icon and a colour; each kind ends in its catch-all', () {
    final List<DefaultCategory> all = DefaultCategories.all;

    expect(all.map((DefaultCategory c) => c.id).toSet(), hasLength(all.length));
    expect(all.map((DefaultCategory c) => c.iconKey), everyElement(isIn(AppIcons.category.keys)));
    expect(all.map((DefaultCategory c) => c.id), containsAll(DefaultCategories.addedV25));
    for (final CategoryKind kind in CategoryKind.values) {
      expect(all.lastWhere((DefaultCategory c) => c.kind == kind).id, DefaultCategories.catchAllOf(kind));
    }
  });

  test('every icon to pick exists and has a colour', () {
    expect(AppIcons.pickable.toSet(), hasLength(AppIcons.pickable.length));
    expect(AppIcons.pickable, everyElement(allOf(isIn(AppIcons.category.keys), isIn(CategoryTones.byIcon.keys))));
  });

  test('no name repeats within a kind, across the defaults and the suggestions', () {
    final AppLocalizations vi = lookupAppLocalizations(const Locale('vi'));

    for (final CategoryKind kind in CategoryKind.values) {
      final List<String> names = <String>[
        for (final DefaultCategory c in DefaultCategories.all) if (c.kind == kind) c.name.toLowerCase(),
        for (final CategorySuggestion s in CategorySuggestions.of(vi, kind)) s.name.toLowerCase(),
      ];

      expect(names.toSet(), hasLength(names.length));
      expect(CategorySuggestions.of(vi, kind).map((CategorySuggestion s) => s.iconKey), everyElement(isIn(AppIcons.category.keys)));
    }
  });
}
