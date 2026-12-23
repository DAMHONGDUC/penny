import 'dart:async';
import 'dart:typed_data';

import 'package:penny/features/ai/domain/ai_gateway.dart';

/// Gemini in tests: counts what it was asked and answers with what the test set, or fails, or never answers.
final class FakeAi implements AiGateway {
  List<AiNote> notes = const <AiNote>[];
  String? category;
  AiBill bill = const AiBill();
  Object? error;
  bool silent = false;

  final List<String> sentences = <String>[];
  final List<String> titles = <String>[];
  final List<Uint8List> photos = <Uint8List>[];
  AiCategoryNames? names;

  int get calls => sentences.length + titles.length + photos.length;

  Future<T> _answer<T>(T value) {
    if (error case final Object e) return Future<T>.error(e);

    return silent ? Completer<T>().future : Future<T>.value(value);
  }

  @override
  Future<List<AiNote>> readNote(String sentence, {required DateTime today, required AiCategoryNames categories}) {
    sentences.add(sentence);
    names = categories;

    return _answer(notes);
  }

  @override
  Future<String?> pickCategory(String title, List<String> names) {
    titles.add(title);

    return _answer(category);
  }

  @override
  Future<AiBill> readBill(Uint8List jpeg, {required DateTime today, required AiCategoryNames categories}) {
    photos.add(jpeg);
    names = categories;

    return _answer(bill);
  }
}
