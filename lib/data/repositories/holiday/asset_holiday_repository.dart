import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../utils/result.dart';
import 'holiday_repository.dart';

/// Bundled-asset [HolidayRepository] reading `assets/data/holidays-id.json`.
class AssetHolidayRepository implements HolidayRepository {
  AssetHolidayRepository({
    AssetBundle? bundle,
    this.assetPath = 'assets/data/holidays-id.json',
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String assetPath;

  List<HolidayEntry>? _cachedAll;

  @override
  Future<Result<List<HolidayEntry>>> holidaysForYear(int year) async {
    try {
      final all = _cachedAll ??= await _loadAll();
      final prefix = '${year.toString().padLeft(4, '0')}-';
      final matches = all
          .where((entry) => entry.date.startsWith(prefix))
          .toList(growable: false);
      return Result.ok(List<HolidayEntry>.unmodifiable(matches));
    } on Exception catch (error) {
      return Result.error(error);
    }
  }

  Future<List<HolidayEntry>> _loadAll() async {
    final rawText = await _bundle.loadString(assetPath);
    final decoded = jsonDecode(rawText);
    final List<Object?> rawRows;
    if (decoded is List) {
      rawRows = decoded;
    } else if (decoded is Map) {
      final map = Map<String, Object?>.from(decoded);
      final list = map['holidays'] ?? map['data'];
      rawRows = list is List ? list : const [];
    } else {
      rawRows = const [];
    }

    final entries = <HolidayEntry>[];
    for (final item in rawRows) {
      if (item is! Map) continue;
      final row = Map<String, Object?>.from(item);
      final rawDate = (row['date'] ?? row['holiday_date'] ?? row['tanggal'])
          ?.toString()
          .trim();
      if (rawDate == null || rawDate.length < 10) continue;
      final date = rawDate.substring(0, 10);
      if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date)) continue;

      final rawName = (row['name'] ?? row['description'] ?? row['nama'])
          ?.toString()
          .trim();
      final name = (rawName == null || rawName.isEmpty)
          ? 'Hari Libur Nasional'
          : rawName;

      final isJoint =
          row['is_joint'] == true ||
          row['is_joint'] == 1 ||
          row['is_joint_leave'] == true ||
          row['is_joint_leave'] == 1 ||
          row['is_cuti_bersama'] == true ||
          row['is_cuti_bersama'] == 1;

      entries.add(HolidayEntry(date: date, name: name, isJoint: isJoint));
    }

    entries.sort((a, b) => a.date.compareTo(b.date));
    return entries;
  }
}
