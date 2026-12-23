import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/text_reader.dart';
import '../ai/providers.dart';
import '../bills/providers.dart';
import '../categories/providers.dart';
import '../transactions/providers.dart';
import 'data/bill_reader.dart';

/// Reading a bill into the add form; apart from [billPhotosProvider], as the photo is never kept.
/// iOS only: Android has neither Gemini nor a text reader of its own yet.
final Provider<bool> billScanProvider = Provider<bool>((Ref ref) => Platform.isIOS);

/// The camera screen offers Bill: to read one, or to keep its photo.
final Provider<bool> billModeProvider = Provider<bool>((Ref ref) => ref.watch(billScanProvider) || ref.watch(billPhotosProvider));

final Provider<BillReader> billReaderProvider = Provider<BillReader>(
  (Ref ref) => BillReader(
    advisor: ref.watch(categoryAdvisorProvider),
    categories: ref.watch(readCategoriesProvider),
    ai: () => ref.read(aiGatewayProvider),
    readText: TextReader.readRows,
  ),
);
