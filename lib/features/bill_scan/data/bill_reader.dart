import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/utils/image_shrink.dart';
import '../../../core/utils/month_utils.dart';
import '../../ai/domain/ai_ask.dart';
import '../../ai/domain/ai_gateway.dart';
import '../../categories/domain/entities/category.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../../transactions/data/category_advisor.dart';
import '../../transactions/domain/entities/add_prefill.dart';
import '../domain/bill_parser.dart';
import '../domain/bill_reading.dart';

/// Reads a bill photo into a filled-in add form: Gemini when the user agreed, else the phone's own text recognition.
/// The photo is not kept: the one file made for the phone's reader is deleted whatever happens.
final class BillReader {
  const BillReader({required this.advisor, required this.categories, required this.ai, required this.readText, this.temporary = getTemporaryDirectory});

  static const String folder = 'penny_bill_scan';
  static const String _file = 'bill.jpg';

  /// Enough to read a bill by, and small to send.
  static const int edge = 1024;

  /// The phone's own reader gets more of the small print, as nothing is sent.
  static const int _phoneEdge = 2048;

  final CategoryAdvisor advisor;
  final Future<List<Category>> Function(String month, CategoryKind kind) categories;
  final AiGateway? Function() ai;

  /// The text lines in a picture file.
  final Future<List<String>> Function(String path) readText;
  final Future<Directory> Function() temporary;

  /// An empty prefill when nothing could be read.
  Future<AddPrefill> read(Uint8List photo, DateTime now) async {
    final BillReading? byGemini = await _byGemini(photo, now);
    final BillReading reading = byGemini == null || byGemini.isEmpty ? await _onPhone(photo, now) : byGemini;

    AppLogger.info(LogFlow.bills, 'scan/read', 'bill read', <String, Object?>{'gemini': byGemini != null, 'amount': reading.total != null, 'shop': reading.shop.isNotEmpty, 'day': reading.at != null});
    if (reading.isEmpty) return const AddPrefill();

    return AddPrefill(
      amount: reading.total,
      title: reading.shop,
      note: reading.items.join(', '),
      at: reading.at,
      category: CategoryAdvisor.named(reading.category, await categories(MonthUtils.keyOf(reading.at ?? now), CategoryKind.expense)),
    );
  }

  Future<BillReading?> _byGemini(Uint8List photo, DateTime now) async {
    final AiGateway? gemini = ai();

    if (gemini == null) return null;
    final AiBill? bill = await AiAsk.orNull('bill', AiWait.bill, () async {
      final AiCategoryNames names = (expense: CategoryAdvisor.names(await categories(MonthUtils.keyOf(now), CategoryKind.expense)), income: const <String>[]);

      return gemini.readBill(await ImageShrink.toJpeg(photo, edge: edge), today: now, categories: names);
    });

    return bill == null ? null : BillReading(shop: bill.shop ?? '', total: bill.total, at: _at(bill, now), items: bill.items, category: bill.category);
  }

  /// The printed day at the printed hour; with no hour, the hour of the scan.
  static DateTime? _at(AiBill bill, DateTime now) {
    final DateTime? day = bill.day;

    if (day == null) return null;
    final DateTime at = DateTime(day.year, day.month, day.day, bill.time?.hour ?? now.hour, bill.time?.minute ?? now.minute);

    return at.isAfter(now) ? now : at;
  }

  Future<BillReading> _onPhone(Uint8List photo, DateTime now) async {
    Directory? own;

    try {
      own = Directory(p.join((await temporary()).path, folder));
      // Left behind only if the app was closed in the middle of the last reading.
      await _clear(own);
      await own.create(recursive: true);
      final File file = await File(p.join(own.path, _file)).writeAsBytes(await ImageShrink.toJpeg(photo, edge: _phoneEdge), flush: true);

      return BillParser.parse(await readText(file.path), now);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'scan/readOnPhone', 'could not read the bill on the phone', error, stackTrace, <String, Object?>{'bytes': photo.length});

      return const BillReading();
    } finally {
      if (own != null) await _clear(own);
    }
  }

  static Future<void> _clear(Directory own) async {
    try {
      if (await own.exists()) await own.delete(recursive: true);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'scan/clear', 'could not delete the bill photo after reading', error, stackTrace);
    }
  }
}
