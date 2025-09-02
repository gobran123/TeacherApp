import 'dart:io';
import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:open_file/open_file.dart';
import 'package:intl/intl.dart';
import '../../data/models/enhanced_attendance_model.dart';
import '../../data/models/enhanced_grade_model.dart';
import '../../data/models/enhanced_behavior_model.dart';
import '../../data/models/student_model.dart';

class ReportsService extends GetxService {
  final RxBool _isGenerating = false.obs;
  
  bool get isGenerating => _isGenerating.value;
  
  // تقرير الحضور والغياب PDF
  Future<File?> generateAttendanceReportPDF({
    required List<EnhancedAttendanceModel> attendanceList,
    required List<StudentModel> students,
    required String className,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      _isGenerating.value = true;
      
      final pdf = pw.Document();
      final arabicFont = await PdfGoogleFonts.notoSansArabicRegular();
      
      pdf.addPage(
        pw.MultiPage(
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(
            base: arabicFont,
            bold: arabicFont,
          ),
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context context) => [
            // رأس التقرير
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'تقرير الحضور والغياب',
                    style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                    textDirection: pw.TextDirection.rtl,
                  ),
                  pw.Text(
                    DateFormat('yyyy/MM/dd').format(DateTime.now()),
                    style: const pw.TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
            
            pw.SizedBox(height: 20),
            
            // معلومات الفصل
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('الفصل: $className', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                  pw.Text('الفترة: ${DateFormat('yyyy/MM/dd').format(startDate)} - ${DateFormat('yyyy/MM/dd').format(endDate)}'),
                  pw.Text('عدد الطلاب: ${students.length}'),
                ],
              ),
            ),
            
            pw.SizedBox(height: 20),
            
            // جدول الحضور
            pw.Table(
              border: pw.TableBorder.all(),
              columnWidths: {
                0: const pw.FixedColumnWidth(100),
                1: const pw.FlexColumnWidth(2),
                2: const pw.FixedColumnWidth(80),
                3: const pw.FixedColumnWidth(80),
                4: const pw.FixedColumnWidth(80),
                5: const pw.FixedColumnWidth(80),
              },
              children: [
                // رأس الجدول
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('الرقم', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('اسم الطالب', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('حاضر', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('غائب', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('متأخر', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('النسبة', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                  ],
                ),
                
                // صفوف الطلاب
                ...students.map((student) {
                  final studentAttendance = attendanceList.where((a) => a.studentId == student.id.toString()).toList();
                  final stats = AttendanceStatsModel.fromAttendanceList(studentAttendance);
                  
                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(student.studentId),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(student.name),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(stats.presentDays.toString()),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(stats.absentDays.toString()),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(stats.lateDays.toString()),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('${stats.attendanceRate.toStringAsFixed(1)}%'),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ],
        ),
      );
      
      final output = await getApplicationDocumentsDirectory();
      final file = File('${output.path}/attendance_report_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());
      
      return file;
    } catch (e) {
      print('خطأ في إنشاء تقرير الحضور PDF: $e');
      Get.snackbar('خطأ', 'فشل في إنشاء التقرير');
      return null;
    } finally {
      _isGenerating.value = false;
    }
  }
  
  // تقرير الدرجات PDF
  Future<File?> generateGradesReportPDF({
    required List<EnhancedGradeModel> grades,
    required List<StudentModel> students,
    required String className,
    required String subjectName,
  }) async {
    try {
      _isGenerating.value = true;
      
      final pdf = pw.Document();
      final arabicFont = await PdfGoogleFonts.notoSansArabicRegular();
      
      pdf.addPage(
        pw.MultiPage(
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(
            base: arabicFont,
            bold: arabicFont,
          ),
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context context) => [
            // رأس التقرير
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'تقرير الدرجات',
                    style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                    textDirection: pw.TextDirection.rtl,
                  ),
                  pw.Text(
                    DateFormat('yyyy/MM/dd').format(DateTime.now()),
                    style: const pw.TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
            
            pw.SizedBox(height: 20),
            
            // معلومات التقرير
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('الفصل: $className', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                  pw.Text('المادة: $subjectName'),
                  pw.Text('عدد الطلاب: ${students.length}'),
                ],
              ),
            ),
            
            pw.SizedBox(height: 20),
            
            // جدول الدرجات
            pw.Table(
              border: pw.TableBorder.all(),
              columnWidths: {
                0: const pw.FixedColumnWidth(80),
                1: const pw.FlexColumnWidth(2),
                2: const pw.FixedColumnWidth(80),
                3: const pw.FixedColumnWidth(80),
                4: const pw.FixedColumnWidth(100),
                5: const pw.FixedColumnWidth(80),
              },
              children: [
                // رأس الجدول
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('الرقم', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('اسم الطالب', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('الدرجة', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('النسبة', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('التقدير', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('الترتيب', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ),
                  ],
                ),
                
                // صفوف الطلاب
                ...students.asMap().entries.map((entry) {
                  final index = entry.key;
                  final student = entry.value;
                  
                  final studentGrades = grades.where((g) => g.studentId == student.id.toString()).toList();
                  final stats = StudentGradeStatsModel.fromGradeList(
                    student.id.toString(),
                    grades.isNotEmpty ? grades.first.subjectId : '',
                    studentGrades,
                  );
                  
                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(student.studentId),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(student.name),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(stats.obtainedMarks.toStringAsFixed(1)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('${stats.averageGrade.toStringAsFixed(1)}%'),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(stats.overallGrade),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text((index + 1).toString()),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ],
        ),
      );
      
      final output = await getApplicationDocumentsDirectory();
      final file = File('${output.path}/grades_report_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());
      
      return file;
    } catch (e) {
      print('خطأ في إنشاء تقرير الدرجات PDF: $e');
      Get.snackbar('خطأ', 'فشل في إنشاء التقرير');
      return null;
    } finally {
      _isGenerating.value = false;
    }
  }
  
  // تصدير الحضور إلى Excel
  Future<File?> exportAttendanceToExcel({
    required List<EnhancedAttendanceModel> attendanceList,
    required List<StudentModel> students,
    required String className,
  }) async {
    try {
      _isGenerating.value = true;
      
      var excel = Excel.createExcel();
      Sheet sheet = excel['الحضور والغياب'];
      
      // إعداد رأس الجدول
      sheet.cell(CellIndex.indexByString("A1")).value = 'الرقم';
      sheet.cell(CellIndex.indexByString("B1")).value = 'اسم الطالب';
      sheet.cell(CellIndex.indexByString("C1")).value = 'حاضر';
      sheet.cell(CellIndex.indexByString("D1")).value = 'غائب';
      sheet.cell(CellIndex.indexByString("E1")).value = 'متأخر';
      sheet.cell(CellIndex.indexByString("F1")).value = 'نسبة الحضور';
      
      // إضافة بيانات الطلاب
      for (int i = 0; i < students.length; i++) {
        final student = students[i];
        final studentAttendance = attendanceList.where((a) => a.studentId == student.id.toString()).toList();
        final stats = AttendanceStatsModel.fromAttendanceList(studentAttendance);
        
        int row = i + 2;
        sheet.cell(CellIndex.indexByString("A$row")).value = student.studentId;
        sheet.cell(CellIndex.indexByString("B$row")).value = student.name;
        sheet.cell(CellIndex.indexByString("C$row")).value = stats.presentDays;
        sheet.cell(CellIndex.indexByString("D$row")).value = stats.absentDays;
        sheet.cell(CellIndex.indexByString("E$row")).value = stats.lateDays;
        sheet.cell(CellIndex.indexByString("F$row")).value = '${stats.attendanceRate.toStringAsFixed(1)}%';
      }
      
      final output = await getApplicationDocumentsDirectory();
      final file = File('${output.path}/attendance_${DateTime.now().millisecondsSinceEpoch}.xlsx');
      await file.writeAsBytes(excel.encode()!);
      
      return file;
    } catch (e) {
      print('خطأ في تصدير الحضور إلى Excel: $e');
      Get.snackbar('خطأ', 'فشل في تصدير البيانات');
      return null;
    } finally {
      _isGenerating.value = false;
    }
  }
  
  // تصدير الدرجات إلى Excel
  Future<File?> exportGradesToExcel({
    required List<EnhancedGradeModel> grades,
    required List<StudentModel> students,
    required String className,
    required String subjectName,
  }) async {
    try {
      _isGenerating.value = true;
      
      var excel = Excel.createExcel();
      Sheet sheet = excel['الدرجات'];
      
      // إعداد رأس الجدول
      sheet.cell(CellIndex.indexByString("A1")).value = 'الرقم';
      sheet.cell(CellIndex.indexByString("B1")).value = 'اسم الطالب';
      sheet.cell(CellIndex.indexByString("C1")).value = 'الدرجة';
      sheet.cell(CellIndex.indexByString("D1")).value = 'النسبة';
      sheet.cell(CellIndex.indexByString("E1")).value = 'التقدير';
      sheet.cell(CellIndex.indexByString("F1")).value = 'الترتيب';
      
      // إضافة بيانات الطلاب
      for (int i = 0; i < students.length; i++) {
        final student = students[i];
        final studentGrades = grades.where((g) => g.studentId == student.id.toString()).toList();
        final stats = StudentGradeStatsModel.fromGradeList(
          student.id.toString(),
          grades.isNotEmpty ? grades.first.subjectId : '',
          studentGrades,
        );
        
        int row = i + 2;
        sheet.cell(CellIndex.indexByString("A$row")).value = student.studentId;
        sheet.cell(CellIndex.indexByString("B$row")).value = student.name;
        sheet.cell(CellIndex.indexByString("C$row")).value = stats.obtainedMarks;
        sheet.cell(CellIndex.indexByString("D$row")).value = '${stats.averageGrade.toStringAsFixed(1)}%';
        sheet.cell(CellIndex.indexByString("E$row")).value = stats.overallGrade;
        sheet.cell(CellIndex.indexByString("F$row")).value = i + 1;
      }
      
      final output = await getApplicationDocumentsDirectory();
      final file = File('${output.path}/grades_${DateTime.now().millisecondsSinceEpoch}.xlsx');
      await file.writeAsBytes(excel.encode()!);
      
      return file;
    } catch (e) {
      print('خطأ في تصدير الدرجات إلى Excel: $e');
      Get.snackbar('خطأ', 'فشل في تصدير البيانات');
      return null;
    } finally {
      _isGenerating.value = false;
    }
  }
  
  // طباعة التقرير
  Future<void> printReport(File pdfFile) async {
    try {
      final bytes = await pdfFile.readAsBytes();
      await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => bytes);
    } catch (e) {
      print('خطأ في طباعة التقرير: $e');
      Get.snackbar('خطأ', 'فشل في طباعة التقرير');
    }
  }
  
  // مشاركة التقرير
  Future<void> shareReport(File file) async {
    try {
      await Printing.sharePdf(
        bytes: await file.readAsBytes(),
        filename: file.path.split('/').last,
      );
    } catch (e) {
      print('خطأ في مشاركة التقرير: $e');
      Get.snackbar('خطأ', 'فشل في مشاركة التقرير');
    }
  }
  
  // فتح التقرير
  Future<void> openReport(File file) async {
    try {
      await OpenFile.open(file.path);
    } catch (e) {
      print('خطأ في فتح التقرير: $e');
      Get.snackbar('خطأ', 'فشل في فتح التقرير');
    }
  }
}