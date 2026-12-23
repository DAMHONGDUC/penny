import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/ai/domain/ai_answers.dart';
import 'package:penny/features/ai/domain/ai_gateway.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';

void main() {
  final DateTime today = DateTime(2026, 12, 23, 14);
  const AiCategoryNames names = (expense: <String>['Ăn uống', 'Cà phê'], income: <String>['Lương']);

  test('a good answer is read whole', () {
    final AiNote note = AiAnswers.notes(
      '{"transactions":[{"title":" cà  phê ","amount":45000,"kind":"expense","category":"cà phê","date":"2026-12-22","time":"07:30"}]}',
      today: today,
      categories: names,
    ).single;

    expect((note.title, note.amount, note.kind, note.category, note.day, note.time), ('cà phê', 45000, CategoryKind.expense, 'Cà phê', DateTime(2026, 12, 22), (hour: 7, minute: 30)));
  });

  test('anything out of range or made up is dropped', () {
    final List<AiNote> notes = AiAnswers.notes(
      '{"transactions":['
      '{"title":"a","amount":-5,"category":"Du lịch","date":"2027-01-01","time":"25:00"},'
      '{"title":"b","amount":9999999999,"category":"Lương","date":"2026-02-31"},'
      '{"title":7,"amount":"45k","kind":"income","category":"Lương","date":"1990-01-01"},'
      '"text"]}',
      today: today,
      categories: names,
    );

    expect(notes.map((AiNote n) => n.amount), everyElement(isNull));
    expect(notes.map((AiNote n) => n.day), everyElement(isNull));
    expect(notes.map((AiNote n) => n.time), everyElement(isNull));
    expect(notes.map((AiNote n) => n.category), <String?>[null, null, 'Lương']);
    expect(notes.last.title, '');
  });

  test('an answer that is not the asked-for JSON throws, without repeating it', () {
    for (final String? answer in <String?>[null, '', 'my secret sentence', '[1]', '{"transactions":"my secret"}']) {
      expect(
        () => AiAnswers.notes(answer, today: today, categories: names),
        throwsA(isA<AiAnswerException>().having((AiAnswerException e) => '$e', 'text', isNot(contains('secret')))),
        reason: '$answer',
      );
    }
  });

  test('a bill keeps what is there and leaves the rest empty', () {
    final AiBill bill = AiAnswers.bill('{"shop":"WinMart","items":["Sữa",3,"Gạo"]}', today: today, categories: names);

    expect((bill.shop, bill.total, bill.day), ('WinMart', null, null));
    expect(bill.items, <String>['Sữa', 'Gạo']);
    expect(AiAnswers.bill('{}', today: today, categories: names).isEmpty, isTrue);
  });
}
