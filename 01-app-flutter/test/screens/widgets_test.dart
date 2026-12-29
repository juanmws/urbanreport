import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urbanreport/models/report.dart';
import 'package:urbanreport/ui/report_types.dart';
import 'package:urbanreport/ui/status_style.dart';
import 'package:urbanreport/widgets/report_card.dart';
import 'package:urbanreport/widgets/status_chip.dart';

Report demoReport() => Report(
      id: 1,
      userId: 2,
      type: 'basura acumulada',
      title: 'Basura en la esquina',
      description: 'Desc',
      photoUrl: '/uploads/x.png',
      latitude: 8.98,
      longitude: -79.52,
      status: 'pendiente',
      createdAt: DateTime(2026, 7, 14),
      updatedAt: DateTime(2026, 7, 14),
      authorName: 'Ana',
    );

void main() {
  test('hay 10 tipos y statusLabel traduce los estados', () {
    expect(kReportTypes, hasLength(10));
    expect(kReportTypes, contains('huecos en la calle'));
    expect(statusLabel('en_proceso'), 'En proceso');
    expect(kStatuses, ['pendiente', 'en_proceso', 'resuelto']);
  });

  testWidgets('StatusChip muestra la etiqueta legible', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: StatusChip(status: 'resuelto'))));
    expect(find.text('Resuelto'), findsOneWidget);
  });

  testWidgets('ReportCard muestra titulo y responde al tap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: ReportCard(report: demoReport(), onTap: () => tapped = true)),
    ));
    expect(find.text('Basura en la esquina'), findsOneWidget);
    await tester.tap(find.byType(ReportCard));
    expect(tapped, true);
  });
}
