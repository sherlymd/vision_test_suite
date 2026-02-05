import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:vision_test_suite/data/models/cover_test_model.dart';
import 'package:vision_test_suite/data/models/stereopsis_model.dart';
import 'package:vision_test_suite/data/models/visual_field_model.dart';

class PDFExportService {
  Future<File> generateStereopsisPDF(StereopsisTestResult result, String patientName) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader('Stereopsis Test Report'),
              _buildPatientInfo(patientName, result.date),
              pw.SizedBox(height: 30),
              pw.Text('Results Summary', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                headers: ['Metric', 'Value'],
                data: [
                  ['Depth Perception Grade', result.grade.label],
                  ['Description', result.grade.description],
                  ['Score', '${result.score} / ${result.totalRounds}'],
                  ['Accuracy', '${(result.score / result.totalRounds * 100).toInt()}%'],
                ],
              ),
              _buildFooter(),
            ],
          );
        },
      ),
    );
    
    return _savePDF(pdf, 'stereopsis_${result.id}');
  }

  Future<File> generateCoverTestPDF(CoverTestResult result, String patientName) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader('Cover Test Report'),
              _buildPatientInfo(patientName, result.date),
              pw.SizedBox(height: 30),
              pw.Text('Eye Alignment Status', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                headers: ['Eye', 'Status', 'Clinical Indication'],
                data: [
                  ['Right Eye', result.rightEyeStatus.label, result.rightEyeStatus.description],
                  ['Left Eye', result.leftEyeStatus.label, result.leftEyeStatus.description],
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                result.hasDeviation 
                  ? 'Note: Potential ocular deviation detected. Further clinical evaluation is recommended.'
                  : 'Note: No significant ocular deviation detected during this screening.',
                style: pw.TextStyle(fontStyle: pw.FontStyle.italic),
              ),
              _buildFooter(),
            ],
          );
        },
      ),
    );
    
    return _savePDF(pdf, 'cover_test_${result.id}');
  }

  Future<File> generateVisualFieldPDF(VisualFieldResult result, String patientName) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader('Visual Field Report'),
              _buildPatientInfo(patientName, result.date),
              pw.SizedBox(height: 30),
              pw.Text('Sensitivity Summary', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('Overall Sensitivity: ${(result.overallSensitivity * 100).toInt()}%'),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                headers: ['Quadrant', 'Sensitivity Score'],
                data: result.quadrantSensitivity.entries.map((e) => [
                  e.key.name.toUpperCase(),
                  '${(e.value * 100).toInt()}%'
                ]).toList(),
              ),
              _buildFooter(),
            ],
          );
        },
      ),
    );
    
    return _savePDF(pdf, 'visual_field_${result.id}');
  }

  pw.Widget _buildHeader(String title) {
    return pw.Header(
      level: 0,
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(title, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
          pw.Text('Vision Test Suite', style: pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
        ],
      ),
    );
  }

  pw.Widget _buildPatientInfo(String name, DateTime date) {
    return pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 20),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Patient: $name'),
          pw.Text('Date: ${DateFormat('MMM dd, yyyy HH:mm').format(date)}'),
        ],
      ),
    );
  }

  pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.Spacer(),
        pw.Divider(),
        pw.Text(
          'Disclaimer: This report is for screening purposes only and does not constitute a clinical diagnosis. Please consult an eye care professional for a comprehensive exam.',
          style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700, fontStyle: pw.FontStyle.italic),
          textAlign: pw.TextAlign.center,
        ),
      ],
    );
  }

  Future<File> _savePDF(pw.Document pdf, String fileName) async {
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/$fileName.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }
}
