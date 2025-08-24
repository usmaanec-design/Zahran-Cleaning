import 'dart:io' if (dart.library.html) 'dart:io' show File; // dart:io used only off-web
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart' if (dart.library.html) 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
// Conditional import: on web, provide a Blob download helper; on others, a no-op stub
import '../utils/web_download_stub.dart'
  if (dart.library.html) '../utils/web_download_html.dart' as webdl;

class ExcelExportService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  // Safe mode disables styles/borders/widths to avoid any potential XLSX corruption on some viewers
  final bool _safeMode = false;

  Future<void> exportSummary({
    required bool isArabic,
    String? supervisorId,
    String? supervisorName,
  }) async {
    // Web is not supported due to dart:io, path_provider, and share_plus
    if (kIsWeb) {
      throw UnsupportedError('Export to Excel is not supported on web builds. Please use mobile/desktop.');
    }
    // Fetch data (project-wide)
    final totalSupervisors = await _count('supervisors');
    final foremenSnap = await _db.collection('foremen').get();
    final totalForemen = foremenSnap.docs.length;
    final vehiclesSnap = await _db.collection('vehicles').get();
    final totalVehicles = vehiclesSnap.docs.length;
    final vehiclesInWorkshop = vehiclesSnap.docs.where((d) => (d.data()['inWorkshop'] ?? false) == true).length;
    final totalDrivers = await _count('drivers');
    // Inventory items (collection used by app: inventoryItems)
    final inventorySnap = supervisorId == null
        ? await _db.collection('inventoryItems').get()
        : await _db
            .collection('inventoryItems')
            .where('supervisorId', isEqualTo: supervisorId)
            .get();

    // Item assignments for assignment log
    final assignmentsSnap = supervisorId == null
        ? await _db.collection('itemAssignments').get()
        : await _db
            .collection('itemAssignments')
            .where('supervisorId', isEqualTo: supervisorId)
            .get();

    // For supervisor-specific data
    List<QueryDocumentSnapshot<Map<String, dynamic>>> foremenForSup = [];
    List<QueryDocumentSnapshot<Map<String, dynamic>>> vehiclesForSup = [];
    int totalLabourForSup = 0;
    int complaintsForSup = 0;
    bool hasRecentAttendance = false;
    if (supervisorId != null) {
      foremenForSup = (await _db
              .collection('foremen')
              .where('supervisorId', isEqualTo: supervisorId)
              .get())
          .docs;

      vehiclesForSup = (await _db
              .collection('vehicles')
              .where('assignedSupervisorId', isEqualTo: supervisorId)
              .get())
          .docs;

      // Sum labour across foremen (uses field totalAssignedLabour if present)
      totalLabourForSup = foremenForSup
          .map((d) => (d.data()['totalAssignedLabour'] as int?) ?? 0)
          .fold(0, (a, b) => a + b);

      // Attendance: avoid composite index by not using orderBy; compute latest locally
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 7));
      try {
        final attSnap = await _db
            .collection('attendance_logs')
            .where('supervisorId', isEqualTo: supervisorId)
            .get();
        DateTime latest = DateTime.fromMillisecondsSinceEpoch(0);
        for (final d in attSnap.docs) {
          final ts = d.data()['timestamp'];
          DateTime tsDate;
          if (ts is Timestamp) {
            tsDate = ts.toDate();
          } else if (ts is DateTime) {
            tsDate = ts;
          } else {
            continue;
          }

          if (tsDate.isAfter(latest)) latest = tsDate;
        }
        hasRecentAttendance = latest.isAfter(start);
      } catch (_) {
        hasRecentAttendance = false;
      }

      // Complaints count for this supervisor
      complaintsForSup = (await _db
              .collection('complaints')
              .where('supervisorId', isEqualTo: supervisorId)
              .get())
          .docs
          .length;
    }

    // Build Excel — force single sheet named 'Summary' from the start
    final excel = Excel.createExcel();
    final defaultSheetName = excel.getDefaultSheet() ?? 'Sheet1';
    // Immediately rename the default to 'Summary' (no new sheet creation)
    try {
      if (defaultSheetName != 'Summary') {
        excel.rename(defaultSheetName, 'Summary');
      }
    } catch (_) {}
    // Work strictly on 'Summary'
    Sheet? _ws = excel.sheets['Summary'] ?? excel.sheets[defaultSheetName];
    String workingName = 'Summary';
    // Make 'Summary' the default active sheet
    try { excel.setDefaultSheet('Summary'); } catch (_) {}

    // Final non-null working sheet
    final sheet = _ws!;

    // Styles
    final headerStyle = CellStyle(
      bold: true,
      fontSize: 12,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );
    final titleStyle = CellStyle(
      bold: true,
      fontSize: 16,
    );
    final sectionHeaderStyle = CellStyle(
      bold: true,
      fontSize: 12,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );
    final centerStyle = CellStyle(
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );

    // Title (merged A1:E1) and Date (A2:E2)
    final today = DateTime.now();
    final dateText = isArabic
        ? 'تاريخ: ${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}'
        : 'Date: ${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final title = isArabic
        ? (supervisorName != null ? 'تقرير المشرف: $supervisorName' : 'ملخص المشروع الكلي')
        : (supervisorName != null ? 'Supervisor Report: $supervisorName' : 'Overall Project Summary');

    sheet.appendRow([title]);
    sheet.appendRow([dateText]);
    // No merges (some mobile Excel viewers corrupt files with merges)
    if (!_safeMode) {
      sheet.cell(CellIndex.indexByString('A1')).cellStyle = titleStyle;
      sheet.cell(CellIndex.indexByString('A2')).cellStyle = centerStyle;
    }

    sheet.appendRow(['']);

    // Headings
    final overallHead = supervisorId == null
        ? (isArabic ? 'الجزء 1: الملخص العام' : 'Part 1: Overall Summary')
        : (isArabic ? 'الجزء 1: ملخص المشرف' : 'Part 1: Supervisor Summary');
    sheet.appendRow([overallHead]);
    _applySectionHeader(sheet, rowIndex1Based: sheet.maxRows);
    final ovHeaders = isArabic ? ['الفئة', 'الإجمالي'] : ['Category', 'Total'];
    sheet.appendRow(ovHeaders);
    _applyRowStyleCount(sheet, rowIndex1Based: sheet.maxRows, style: headerStyle, cols: ovHeaders.length);
    List<List<dynamic>> ovRows;
    if (supervisorId == null) {
      ovRows = [
        [isArabic ? 'إجمالي المشرفين' : 'Total Supervisors', totalSupervisors],
        [isArabic ? 'إجمالي الملاحظين' : 'Total Foremen', totalForemen],
        [isArabic ? 'إجمالي المركبات' : 'Total Vehicles', totalVehicles],
        [isArabic ? 'في الورشة' : 'Vehicles in Workshop', vehiclesInWorkshop],
        [isArabic ? 'إجمالي السائقين' : 'Total Drivers', totalDrivers],
      ];
    } else {
      final vehiclesInWorkshopSup = vehiclesForSup.where((d) => (d.data()['inWorkshop'] ?? false) == true).length;
      final uniqueDrivers = vehiclesForSup
          .map((d) => (d.data()['assignedDriverId'] as String?) ?? '')
          .where((id) => id.isNotEmpty)
          .toSet()
          .length;
      ovRows = [
        [isArabic ? 'إجمالي الملاحظين' : 'Total Foremen', foremenForSup.length],
        [isArabic ? 'إجمالي المركبات' : 'Total Vehicles', vehiclesForSup.length],
        [isArabic ? 'في الورشة' : 'Vehicles in Workshop', vehiclesInWorkshopSup],
        [isArabic ? 'إجمالي العمال' : 'Total Labour', totalLabourForSup],
        [isArabic ? 'إجمالي السائقين' : 'Total Drivers', uniqueDrivers],
      ];
    }
    for (final r in ovRows) { sheet.appendRow(r); }
    _addBorders(sheet, fromRow: sheet.maxRows - ovRows.length + 1, toRow: sheet.maxRows, cols: 2);

    // If supervisor selected, add detailed sections
    if (supervisorId != null) {
      sheet.appendRow(['']);

      // Part 2: Daily Summary
      final part2 = isArabic ? 'الجزء 1: الملخص اليومي' : 'Part 1: Daily Summary';
      sheet.appendRow([part2]);
      _applySectionHeader(sheet, rowIndex1Based: sheet.maxRows);
      final dailyHeaders = isArabic ? ['الفئة', 'العدد'] : ['Category', 'Count'];
      sheet.appendRow(dailyHeaders);
      _applyRowStyleCount(sheet, rowIndex1Based: sheet.maxRows, style: headerStyle, cols: dailyHeaders.length);
      final dailyRows = [
        [isArabic ? 'إجمالي الملاحظين' : 'Total Foremen', foremenForSup.length],
        [isArabic ? 'إجمالي المركبات' : 'Total Vehicles', vehiclesForSup.length],
        [isArabic ? 'إجمالي العمال' : 'Total Labour', totalLabourForSup],
      ];
      for (final r in dailyRows) { sheet.appendRow(r); }
      _addBorders(sheet, fromRow: sheet.maxRows - dailyRows.length + 1, toRow: sheet.maxRows, cols: 2);

      sheet.appendRow(['']);

      // Part 3: Vehicle Assignments
      final part3 = isArabic ? 'الجزء 3: تعيين المركبات' : 'Part 3: Vehicle Assignments';
      sheet.appendRow([part3]);
      _applySectionHeader(sheet, rowIndex1Based: sheet.maxRows);
      final vehHeaders = isArabic ? ['الملاحظ', 'رقم الباب', 'النوع', 'الجولة #1', 'الجولة #2'] : ['Foreman', 'Door #', 'Type', 'Round #1', 'Round #2'];
      sheet.appendRow(vehHeaders);
      _applyRowStyleCount(sheet, rowIndex1Based: sheet.maxRows, style: headerStyle, cols: vehHeaders.length);
      // Build foreman map for names
      final foremanMap = { for (final f in foremenForSup) f.id : f.data() };
      for (final vDoc in vehiclesForSup) {
        final v = vDoc.data();
        final fId = (v['assignedForemanId'] as String?) ?? '';
        final f = foremanMap[fId];
        final fName = _chooseName(isArabic, f?['name_ar'] as String?, f?['name_en'] as String?, fallback: '');
        sheet.appendRow([
          fName.isNotEmpty ? fName : (isArabic ? 'غير معروف' : 'Unknown'),
          v['doorNumber'] ?? '',
          v['vehicleType'] ?? '',
          v['roundNumber1'] ?? '',
          v['roundNumber2'] ?? '',
        ]);
      }
      if (vehiclesForSup.isNotEmpty) {
        _addBorders(sheet, fromRow: sheet.maxRows - vehiclesForSup.length + 1, toRow: sheet.maxRows, cols: 5);
      }

      sheet.appendRow(['']);

      // Part 5: Other Records
      final part5 = isArabic ? 'الجزء 5: سجلات أخرى' : 'Part 5: Other Records';
      sheet.appendRow([part5]);
      _applySectionHeader(sheet, rowIndex1Based: sheet.maxRows);
      final otherHeaders = isArabic ? ['الفئة', 'الحالة'] : ['Category', 'Status'];
      sheet.appendRow(otherHeaders);
      _applyRowStyleCount(sheet, rowIndex1Based: sheet.maxRows, style: headerStyle, cols: otherHeaders.length);
      final attText = hasRecentAttendance
          ? (isArabic ? 'سجل حضور موجود' : 'Attendance exists')
          : (isArabic ? 'لا توجد سجلات حضور' : 'No attendance records');
      final otherRows = [
        [isArabic ? 'أحدث حاضری' : 'Recent Attendance', attText],
        [isArabic ? 'إجمالي الشكاوى' : 'Total Complaints', complaintsForSup],
      ];
      for (final r in otherRows) { sheet.appendRow(r); }
      _addBorders(sheet, fromRow: sheet.maxRows - otherRows.length + 1, toRow: sheet.maxRows, cols: 2);

      sheet.appendRow(['']);

      // Part 2: Foremen Details (placed later for readability)
      final part2b = isArabic ? 'الجزء 2: تفاصيل الملاحظين' : 'Part 2: Foremen Details';
      sheet.appendRow([part2b]);
      _applySectionHeader(sheet, rowIndex1Based: sheet.maxRows);
      final fHeaders = isArabic ? ['اسم الملاحظ', 'إجمالي العمال', 'رقم الجولة', 'الهاتف'] : ['Foreman Name', 'Total Labour', 'Round ID', 'Phone'];
      sheet.appendRow(fHeaders);
      _applyRowStyleCount(sheet, rowIndex1Based: sheet.maxRows, style: headerStyle, cols: fHeaders.length);
      // Sort by labour desc
      final sortedForemen = List.of(foremenForSup);
      sortedForemen.sort((a, b) => ((b.data()['totalAssignedLabour'] ?? 0) as int).compareTo((a.data()['totalAssignedLabour'] ?? 0) as int));
      for (final f in sortedForemen) {
        final data = f.data();
        final name = _chooseName(isArabic, data['name_ar'] as String?, data['name_en'] as String?, fallback: data['email'] as String?);
        sheet.appendRow([
          name,
          data['totalAssignedLabour'] ?? 0,
          data['roundNumber'] ?? '',
          data['phone'] ?? '',
        ]);
      }
      if (sortedForemen.isNotEmpty) {
        _addBorders(sheet, fromRow: sheet.maxRows - sortedForemen.length + 1, toRow: sheet.maxRows, cols: 4);
      }

      sheet.appendRow(['']);

      // Assignment Log
      sheet.appendRow(['']);
      final rightTitleRow = sheet.maxRows + 1; // next row after blank
      sheet.appendRow([isArabic ? 'سجل تخصيص المخزون' : 'Inventory Assignment Log']);
      _applyRowStyleCount(sheet, rowIndex1Based: sheet.maxRows, style: sectionHeaderStyle, cols: 1);
      final assignHeaders = isArabic
          ? ['اسم العنصر', 'الكمية', 'تاريخ التخصيص', 'الفورمان']
          : ['Item Name', 'Quantity', 'Assigned Date', 'Foreman'];
      sheet.appendRow(assignHeaders);
      _applyRowStyleCount(sheet, rowIndex1Based: sheet.maxRows, style: headerStyle, cols: assignHeaders.length);
      final assignStart = sheet.maxRows + 1;
      for (final d in assignmentsSnap.docs) {
        final data = d.data();
        final itemName = (data['itemName'] as String?) ?? '';
        final qty = ((data['quantity'] as num?) ?? 0).toInt();
        final foremanId = data['foremanId'] as String?;
        final ts = data['dateAssigned'];
        DateTime? date;
        if (ts is Timestamp) date = ts.toDate();
        if (ts is DateTime) date = ts;
        final fDoc = (foremanId != null && foremanId.isNotEmpty)
            ? await _db.collection('foremen').doc(foremanId).get()
            : null;
        final fName = fDoc != null && fDoc.exists
            ? _chooseName(isArabic, (fDoc.data()!['name_ar'] as String?), (fDoc.data()!['name_en'] as String?), fallback: fDoc.data()!['name'] as String?)
            : '';
        final dateStr = date != null
            ? '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}'
            : '-';
        sheet.appendRow([itemName, qty, dateStr, fName]);
      }
      final assignEnd = sheet.maxRows;
      if (assignEnd >= assignStart) {
        _addBorders(sheet, fromRow: assignStart, toRow: assignEnd, cols: 4);
      }
    }

    // A4-friendly widths with clearer inventory columns
    if (!_safeMode) {
      for (var i = 0; i < 8; i++) {
        if (i == 0) sheet.setColWidth(i, 28); // Item Name wider
        else if (i == 1) sheet.setColWidth(i, 18); // Quantity wider
        else if (i == 2) sheet.setColWidth(i, 18); // Date wider
        else sheet.setColWidth(i, 16);
      }
    }

    // Before saving: keep ONLY 'Summary' and delete all others
    try {
      debugPrint('[ExcelExport] Sheets before cleanup: ${excel.sheets.keys.toList()}');
      // Ensure name is 'Summary' and set as default
      try { excel.setDefaultSheet('Summary'); } catch (_) {}
      // Delete any non-Summary sheet if present
      final toDelete = List<String>.from(excel.sheets.keys.where((k) => k != 'Summary'));
      for (final name in toDelete) {
        excel.delete(name);
      }
      debugPrint('[ExcelExport] Sheets after cleanup: ${excel.sheets.keys.toList()}');
    } catch (_) {}

    // Save file (add timestamp to avoid file cache showing old tabs)
    final now = DateTime.now();
    final ts = '${now.year}${now.month.toString().padLeft(2,'0')}${now.day.toString().padLeft(2,'0')}_${now.hour.toString().padLeft(2,'0')}${now.minute.toString().padLeft(2,'0')}${now.second.toString().padLeft(2,'0')}';
    final fileName = supervisorId == null
        ? (isArabic ? 'ملخص_المشروع_$ts.xlsx' : 'total_project_summary_$ts.xlsx')
        : (isArabic ? 'تقرير_المشرف_${_sanitize(supervisorName ?? 'مشرف')}_$ts.xlsx' : 'supervisor_report_${_sanitize(supervisorName ?? 'supervisor')}_$ts.xlsx');

    final bytes = excel.encode()!;
    final output = await _writeFile(bytes, fileName);

    // Share to user with fallback ASCII filename if target app has issues with Arabic filenames
    try {
      await Share.shareXFiles([XFile(output.path)], text: isArabic ? 'تم إنشاء التقرير' : 'Report generated');
    } catch (e) {
      // Retry with ASCII filename
      try {
        final asciiName = supervisorId == null
            ? 'project_summary_$ts.xlsx'
            : 'supervisor_report_${ts}.xlsx';
        final asciiOut = await _writeFile(bytes, asciiName);
        await Share.shareXFiles([XFile(asciiOut.path)], text: isArabic ? 'تم إنشاء التقرير' : 'Report generated');
      } catch (e2) {
        if (kDebugMode) {
          print('Share failed (retry): $e2');
        }
      }
    }
  }

  Future<int> _count(String collection) async {
    final snap = await _db.collection(collection).get();
    return snap.docs.length;
  }

  String _sanitize(String name) => name.replaceAll(RegExp(r'[^A-Za-z0-9_\-\u0600-\u06FF]'), '_');

  Future<File> _writeFile(List<int> bytes, String fileName) async {
    // This function must not be used on web; guarded by callers.
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/$fileName';
    final file = File(path);
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  String _chooseName(bool isArabic, String? ar, String? en, {String? fallback}) {
    if (isArabic) {
      if ((ar ?? '').trim().isNotEmpty) return ar!;
      if ((en ?? '').trim().isNotEmpty) return en!;
      return (fallback ?? '').trim();
    } else {
      if ((en ?? '').trim().isNotEmpty) return en!;
      if ((ar ?? '').trim().isNotEmpty) return ar!;
      return (fallback ?? '').trim();
    }
  }

  void _applyRowStyle(Sheet sheet, int rowIndex1Based, CellStyle style) {
    if (_safeMode) return;
    final rowIdx = rowIndex1Based - 1;
    for (var c = 0; c < sheet.maxCols; c++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: rowIdx)).cellStyle = style;
    }
  }

  // Apply style to a limited number of columns on a specific row
  void _applyRowStyleCount(
    Sheet sheet, {
    required int rowIndex1Based,
    required CellStyle style,
    required int cols,
  }) {
    if (_safeMode) return;
    final rowIdx = rowIndex1Based - 1;
    final max = cols.clamp(0, sheet.maxCols);
    for (var c = 0; c < max; c++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: rowIdx)).cellStyle = style;
    }
  }

  void _applySectionHeader(Sheet sheet, {required int rowIndex1Based}) {
    if (_safeMode) return;
    final rowIdx = rowIndex1Based - 1;
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIdx)).cellStyle = CellStyle(
      bold: true,
      fontSize: 12,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );
  }

  void _addBorders(Sheet sheet, {required int fromRow, required int toRow, required int cols}) {
    if (_safeMode) return;
    for (int r = fromRow; r <= toRow; r++) {
      for (int c = 0; c < cols; c++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r - 1));
        cell.cellStyle = CellStyle(
          leftBorder: Border(borderStyle: BorderStyle.Thin),
          rightBorder: Border(borderStyle: BorderStyle.Thin),
          topBorder: Border(borderStyle: BorderStyle.Thin),
          bottomBorder: Border(borderStyle: BorderStyle.Thin),
          horizontalAlign: HorizontalAlign.Center,
          verticalAlign: VerticalAlign.Center,
        );
      }
    }
  }

  void _addBordersRange(Sheet sheet, String fromA1, String toA1) {
    if (_safeMode) return;
    final from = _a1ToIndex(fromA1);
    final to = _a1ToIndex(toA1);
    for (int r = from.row; r <= to.row; r++) {
      for (int c = from.col; c <= to.col; c++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r));
        cell.cellStyle = CellStyle(
          leftBorder: Border(borderStyle: BorderStyle.Thin),
          rightBorder: Border(borderStyle: BorderStyle.Thin),
          topBorder: Border(borderStyle: BorderStyle.Thin),
          bottomBorder: Border(borderStyle: BorderStyle.Thin),
          horizontalAlign: HorizontalAlign.Center,
          verticalAlign: VerticalAlign.Center,
        );
      }
    }
  }

  // Convert A1 like 'E10' to zero-based indices
  ({int row, int col}) _a1ToIndex(String a1) {
    final match = RegExp(r'([A-Z]+)(\d+)').firstMatch(a1)!;
    final colStr = match.group(1)!;
    final rowStr = match.group(2)!;
    int col = 0;
    for (int i = 0; i < colStr.length; i++) {
      col = col * 26 + (colStr.codeUnitAt(i) - 'A'.codeUnitAt(0) + 1);
    }
    return (row: int.parse(rowStr) - 1, col: col - 1);
  }

  // ========================= PDF EXPORT =========================
  // Generate and share a styled bilingual PDF (Saudi Arabic + English)
  Future<void> exportSummaryPdf({
    required bool isArabic,
    String? supervisorId,
    String? supervisorName,
  }) async {
    // 1) Gather data similar to Excel export
    final totalSupervisors = await _count('supervisors');
    final foremenSnap = await _db.collection('foremen').get();
    final totalForemen = foremenSnap.docs.length;
    final vehiclesSnap = await _db.collection('vehicles').get();
    final totalVehicles = vehiclesSnap.docs.length;
    final totalDrivers = await _count('drivers');

    // Supervisor-specific datasets
    List<QueryDocumentSnapshot<Map<String, dynamic>>> foremenForSup = [];
    List<QueryDocumentSnapshot<Map<String, dynamic>>> vehiclesForSup = [];
    int totalLabourForSup = 0;
    int complaintsForSup = 0;
    bool hasRecentAttendance = false;
    QuerySnapshot<Map<String, dynamic>>? inventorySnap;
    QuerySnapshot<Map<String, dynamic>>? assignmentsSnap;
    if (supervisorId != null) {
      foremenForSup = (await _db
              .collection('foremen')
              .where('supervisorId', isEqualTo: supervisorId)
              .get())
          .docs;
      vehiclesForSup = (await _db
              .collection('vehicles')
              .where('assignedSupervisorId', isEqualTo: supervisorId)
              .get())
          .docs;
      totalLabourForSup = foremenForSup
          .map((d) => (d.data()['totalAssignedLabour'] as int?) ?? 0)
          .fold(0, (a, b) => a + b);
      complaintsForSup = (await _db
              .collection('complaints')
              .where('supervisorId', isEqualTo: supervisorId)
              .get())
          .docs
          .length;
      // Inventory and assignments
      inventorySnap = await _db
          .collection('inventoryItems')
          .where('supervisorId', isEqualTo: supervisorId)
          .get();
      assignmentsSnap = await _db
          .collection('itemAssignments')
          .where('supervisorId', isEqualTo: supervisorId)
          .get();

      // Attendance last 7 days (no index needed)
      try {
        final now = DateTime.now();
        final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 7));
        final attSnap = await _db
            .collection('attendance_logs')
            .where('supervisorId', isEqualTo: supervisorId)
            .get();
        DateTime latest = DateTime.fromMillisecondsSinceEpoch(0);
        for (final d in attSnap.docs) {
          final ts = d.data()['timestamp'];
          DateTime? dt;
          if (ts is Timestamp) dt = ts.toDate();
          if (ts is DateTime) dt = ts;
          if (dt != null && dt.isAfter(latest)) latest = dt;
        }
        hasRecentAttendance = latest.isAfter(start);
      } catch (_) {
        hasRecentAttendance = false;
      }
    }

    // 2) Load fonts. Prefer an Arabic font when Arabic is selected.
    // Try local assets first (Noto Naskh / Noto Sans / Amiri), then fallback to Poppins.
    pw.Font fontReg;
    pw.Font fontBold;
    if (isArabic) {
      Future<pw.Font?> _try(String path) async {
        try { return pw.Font.ttf(await rootBundle.load(path)); } catch (_) { return null; }
      }
      pw.Font? arReg = await (_try('assets/fonts/NotoNaskhArabic-Regular.ttf') ?? Future.value(null)) ??
                      await (_try('assets/fonts/static/NotoNaskhArabic-Regular.ttf') ?? Future.value(null)) ??
                      await (_try('assets/fonts/NotoNaskhArabic-VariableFont_wght.ttf') ?? Future.value(null)) ??
                      await (_try('assets/fonts/NotoSansArabic-Regular.ttf') ?? Future.value(null)) ??
                      await (_try('assets/fonts/Amiri-Regular.ttf') ?? Future.value(null));
      pw.Font? arBold = await (_try('assets/fonts/NotoNaskhArabic-Bold.ttf') ?? Future.value(null)) ??
                       await (_try('assets/fonts/static/NotoNaskhArabic-Bold.ttf') ?? Future.value(null)) ??
                       await (_try('assets/fonts/NotoNaskhArabic-VariableFont_wght.ttf') ?? Future.value(null)) ??
                       await (_try('assets/fonts/NotoSansArabic-Bold.ttf') ?? Future.value(null)) ??
                       await (_try('assets/fonts/Amiri-Bold.ttf') ?? Future.value(null));

      final arabicFontFound = arReg != null && arBold != null;
      if (!arabicFontFound) {
        // Stop early with a clear message instead of generating unreadable glyph boxes
        throw Exception('Arabic font assets missing. Please add NotoNaskhArabic (Regular/Bold) or Amiri (Regular/Bold) to assets/fonts and rebuild.');
      }

      fontReg = arReg!;
      fontBold = arBold!;
    } else {
      fontReg = pw.Font.ttf(await rootBundle.load('assets/fonts/Poppins-Regular.ttf'));
      fontBold = pw.Font.ttf(await rootBundle.load('assets/fonts/Poppins-Bold.ttf'));
    }

    // 3) Build PDF
    final doc = pw.Document();
    final baseText = pw.TextStyle(font: fontReg, fontSize: 11);
    final boldText = pw.TextStyle(font: fontBold, fontSize: 12);
    final titleText = pw.TextStyle(font: fontBold, fontSize: 18);
    String supTitle = supervisorId == null
        ? (isArabic ? 'ملخص المشروع' : 'Project Summary')
        : (isArabic ? 'تقرير المشرف: ${supervisorName ?? ''}' : 'Supervisor Report: ${supervisorName ?? ''}');

    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          theme: pw.ThemeData.withFont(base: fontReg, bold: fontBold),
          textDirection: isArabic ? pw.TextDirection.rtl : pw.TextDirection.ltr,
          margin: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        ),
        build: (ctx) {
          final content = <pw.Widget>[
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(supTitle, style: titleText),
                pw.Text(_formatNowLocalized(isArabic), style: baseText),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Divider(thickness: 1),
            pw.SizedBox(height: 12),

            // Overview table
            pw.Container(
              decoration: pw.BoxDecoration(borderRadius: pw.BorderRadius.circular(6), color: PdfColors.white),
              child: pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.6),
                columnWidths: {
                  0: const pw.FlexColumnWidth(2),
                  1: const pw.FlexColumnWidth(1),
                },
                children: [
                  _pdfHeaderRow(isArabic ? ['العنصر', 'القيمة'] : ['Item', 'Value'], boldText),
                  if (supervisorId == null) ...[
                    _pdfDataRow(isArabic ? 'المشرفون' : 'Supervisors', '$totalSupervisors', baseText),
                    _pdfDataRow(isArabic ? 'المراقبون' : 'Foremen', '$totalForemen', baseText),
                    _pdfDataRow(isArabic ? 'المركبات' : 'Vehicles', '$totalVehicles', baseText),
                    _pdfDataRow(isArabic ? 'السائقون' : 'Drivers', '$totalDrivers', baseText),
                  ] else ...[
                    _pdfDataRow(isArabic ? 'إجمالي الملاحظين' : 'Foremen', '${foremenForSup.length}', baseText),
                    _pdfDataRow(isArabic ? 'إجمالي المركبات' : 'Vehicles', '${vehiclesForSup.length}', baseText),
                    _pdfDataRow(isArabic ? 'إجمالي العمال' : 'Total Labour', '$totalLabourForSup', baseText),
                    _pdfDataRow(isArabic ? 'السائقون' : 'Drivers',
                        '${vehiclesForSup.map((v) => (v.data()['assignedDriverId'] as String?) ?? '').where((id) => id.isNotEmpty).toSet().length}', baseText),
                    _pdfDataRow(
                        isArabic ? 'الحضور (7 أيام)' : 'Attendance (7d)',
                        hasRecentAttendance ? (isArabic ? 'نعم' : 'Yes') : (isArabic ? 'لا' : 'No'),
                        baseText),
                    _pdfDataRow(isArabic ? 'إجمالي الشكاوى' : 'Complaints', '$complaintsForSup', baseText),
                  ],
                ],
              ),
            ),
            pw.SizedBox(height: 16),
          ];

          if (supervisorId != null) {
            // Daily Summary
            content.addAll([
              pw.Text(isArabic ? 'الملخص اليومي' : 'Daily Summary', style: boldText.copyWith(color: PdfColors.blueGrey800)),
              pw.SizedBox(height: 6),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
                children: [
                  _pdfHeaderRow(isArabic ? ['الفئة', 'العدد'] : ['Category', 'Count'], boldText),
                  _pdfDataRow(isArabic ? 'الملاحظون' : 'Foremen', '${foremenForSup.length}', baseText),
                  _pdfDataRow(isArabic ? 'المركبات' : 'Vehicles', '${vehiclesForSup.length}', baseText),
                  _pdfDataRow(isArabic ? 'العمال' : 'Labour', '$totalLabourForSup', baseText),
                ],
              ),
              pw.SizedBox(height: 16),
            ]);

            // Vehicle Assignments
            final foremanMap = { for (final f in foremenForSup) f.id : f.data() };
            content.addAll([
              pw.Text(isArabic ? 'تعيين المركبات' : 'Vehicle Assignments', style: boldText.copyWith(color: PdfColors.blueGrey800)),
              pw.SizedBox(height: 6),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
                columnWidths: const {
                  0: pw.FlexColumnWidth(2),
                  1: pw.FlexColumnWidth(1),
                  2: pw.FlexColumnWidth(1),
                  3: pw.FlexColumnWidth(1),
                  4: pw.FlexColumnWidth(1),
                },
                children: [
                  _pdfHeaderRow(isArabic ? ['الملاحظ', 'رقم الباب', 'النوع', 'الجولة #1', 'الجولة #2'] : ['Foreman', 'Door #', 'Type', 'Round #1', 'Round #2'], boldText),
                  for (final vDoc in vehiclesForSup)
                    (() {
                      final v = vDoc.data();
                      final fId = (v['assignedForemanId'] as String?) ?? '';
                      final f = foremanMap[fId];
                      final fName = _chooseName(isArabic, f?['name_ar'] as String?, f?['name_en'] as String?, fallback: '');
                      return pw.TableRow(children: [
                        pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8), child: pw.Text(fName.isNotEmpty ? fName : (isArabic ? 'غير معروف' : 'Unknown'), style: baseText)),
                        pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8), child: pw.Text('${v['doorNumber'] ?? ''}', style: baseText)),
                        pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8), child: pw.Text('${v['vehicleType'] ?? ''}', style: baseText)),
                        pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8), child: pw.Text('${v['roundNumber1'] ?? ''}', style: baseText)),
                        pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8), child: pw.Text('${v['roundNumber2'] ?? ''}', style: baseText)),
                      ]);
                    })(),
                ],
              ),
              pw.SizedBox(height: 16),
            ]);

            // Foremen Details
            final sortedForemen = List.of(foremenForSup)
              ..sort((a, b) => ((b.data()['totalAssignedLabour'] ?? 0) as int)
                  .compareTo((a.data()['totalAssignedLabour'] ?? 0) as int));
            content.addAll([
              pw.Text(isArabic ? 'تفاصيل الملاحظين' : 'Foremen Details', style: boldText.copyWith(color: PdfColors.blueGrey800)),
              pw.SizedBox(height: 6),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
                columnWidths: const {
                  0: pw.FlexColumnWidth(2),
                  1: pw.FlexColumnWidth(1),
                  2: pw.FlexColumnWidth(1),
                  3: pw.FlexColumnWidth(2),
                },
                children: [
                  _pdfHeaderRow(isArabic ? ['اسم الملاحظ', 'إجمالي العمال', 'رقم الجولة', 'الهاتف'] : ['Foreman Name', 'Total Labour', 'Round ID', 'Phone'], boldText),
                  for (final f in sortedForemen)
                    (() {
                      final data = f.data();
                      final name = _chooseName(isArabic, data['name_ar'] as String?, data['name_en'] as String?, fallback: data['email'] as String?);
                      return pw.TableRow(children: [
                        pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8), child: pw.Text(name, style: baseText)),
                        pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8), child: pw.Text('${data['totalAssignedLabour'] ?? 0}', style: baseText)),
                        pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8), child: pw.Text('${data['roundNumber'] ?? ''}', style: baseText)),
                        pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8), child: pw.Text('${data['phone'] ?? ''}', style: baseText)),
                      ]);
                    })(),
                ],
              ),
              pw.SizedBox(height: 16),
            ]);

            // Other Records
            final attText = hasRecentAttendance
                ? (isArabic ? 'سجل حضور موجود' : 'Attendance exists')
                : (isArabic ? 'لا توجد سجلات حضور' : 'No attendance records');
            content.addAll([
              pw.Text(isArabic ? 'سجلات أخرى' : 'Other Records', style: boldText.copyWith(color: PdfColors.blueGrey800)),
              pw.SizedBox(height: 6),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
                children: [
                  _pdfHeaderRow(isArabic ? ['الفئة', 'الحالة'] : ['Category', 'Status'], boldText),
                  _pdfDataRow(isArabic ? 'الحضور' : 'Attendance', attText, baseText),
                  _pdfDataRow(isArabic ? 'إجمالي الشكاوى' : 'Total Complaints', '$complaintsForSup', baseText),
                ],
              ),
              pw.SizedBox(height: 16),
            ]);

            // Inventory Assignment Log only (Inventory Report removed)
            if (inventorySnap != null && assignmentsSnap != null && assignmentsSnap.docs.isNotEmpty) {
              content.add(pw.Text(isArabic ? 'سجل تخصيص المخزون' : 'Inventory Assignment Log', style: boldText.copyWith(color: PdfColors.blueGrey800)));
              content.add(pw.SizedBox(height: 6));
              content.add(
                pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
                  columnWidths: const {
                    0: pw.FlexColumnWidth(3),
                    1: pw.FlexColumnWidth(1),
                    2: pw.FlexColumnWidth(2),
                    3: pw.FlexColumnWidth(3),
                  },
                  children: [
                    _pdfHeaderRow(
                      isArabic ? ['اسم العنصر', 'الكمية', 'تاريخ التخصيص', 'الفورمان'] : ['Item Name', 'Quantity', 'Assigned Date', 'Foreman'],
                      boldText,
                    ),
                    for (final d in assignmentsSnap.docs)
                      (() {
                        final data = d.data();
                        final itemName = (data['itemName'] as String?) ?? '';
                        final qty = ((data['quantity'] as num?) ?? 0).toInt();
                        final foremanId = data['foremanId'] as String?;
                        final ts = data['dateAssigned'];
                        DateTime? date;
                        if (ts is Timestamp) date = ts.toDate();
                        if (ts is DateTime) date = ts;
                        final f = (foremanId != null && foremanId.isNotEmpty) ? foremanMap[foremanId] : null;
                        final fName = _chooseName(isArabic, f?['name_ar'] as String?, f?['name_en'] as String?, fallback: f?['name'] as String?);
                        final dateStr = date != null
                            ? '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}'
                            : '-';
                        return pw.TableRow(children: [
                          pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8), child: pw.Text(itemName, style: baseText)),
                          pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8), child: pw.Text('$qty', style: baseText)),
                          pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8), child: pw.Text(dateStr, style: baseText)),
                          pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8), child: pw.Text(fName ?? '-', style: baseText)),
                        ]);
                      })(),
                  ],
                ),
              );
            }
          }

          return content;
        },
      ),
    );

    // 4) Save & share (web vs others)
    final bytes = await doc.save();
    final u8 = Uint8List.fromList(bytes);
    final now = DateTime.now();
    final ts = '${now.year}${now.month.toString().padLeft(2,'0')}${now.day.toString().padLeft(2,'0')}_${now.hour.toString().padLeft(2,'0')}${now.minute.toString().padLeft(2,'0')}${now.second.toString().padLeft(2,'0')}';
    final fileName = supervisorId == null
        ? (isArabic ? 'ملخص_المشروع_$ts.pdf' : 'total_project_summary_$ts.pdf')
        : (isArabic ? 'تقرير_المشرف_${_sanitize(supervisorName ?? 'مشرف')}_$ts.pdf' : 'supervisor_report_${_sanitize(supervisorName ?? 'supervisor')}_$ts.pdf');

    if (kIsWeb) {
      // Always use direct browser download to avoid plugin/caching issues
      try {
        final webName = isArabic ? 'report_$ts.pdf' : fileName;
        await webdl.downloadBytes(filename: webName, bytes: u8, mimeType: 'application/pdf');
      } catch (_) {
        // Fallback to ASCII filename
        final asciiName = supervisorId == null
            ? 'project_summary_$ts.pdf'
            : 'supervisor_report_$ts.pdf';
        await webdl.downloadBytes(filename: asciiName, bytes: u8, mimeType: 'application/pdf');
      }
    } else {
      final file = await _writeFile(u8, fileName);
      await Share.shareXFiles([XFile(file.path)]);
    }
  }

  pw.TableRow _pdfHeaderRow(List<String> titles, pw.TextStyle style) {
    return pw.TableRow(
      decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFEFF2F7)),
      children: titles
          .map((t) => pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                child: pw.Text(t, style: style),
              ))
          .toList(),
    );
  }

  pw.TableRow _pdfDataRow(String left, String right, pw.TextStyle style) {
    return pw.TableRow(children: [
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        child: pw.Text(left, style: style),
      ),
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        child: pw.Text(right, style: style),
      ),
    ]);
  }

  String _formatNowBilingual(bool isArabic) {
    final now = DateTime.now();
    final s = '${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
    return isArabic ? 'التاريخ | Date: $s' : 'Date | التاريخ: $s';
  }

  String _formatNowLocalized(bool isArabic) {
    final now = DateTime.now();
    final s = '${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
    return isArabic ? 'التاريخ: $s' : 'Date: $s';
  }
}
