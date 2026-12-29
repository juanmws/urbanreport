import 'package:flutter/material.dart';

const List<String> kReportTypes = [
  'huecos en la calle',
  'alumbrado dañado',
  'basura acumulada',
  'árboles caídos',
  'fugas de agua',
  'señalización dañada',
  'semáforos averiados',
  'animales abandonados',
  'infraestructura deteriorada',
  'otros',
];

IconData iconForType(String type) {
  switch (type) {
    case 'huecos en la calle':
      return Icons.dangerous;
    case 'alumbrado dañado':
      return Icons.lightbulb;
    case 'basura acumulada':
      return Icons.delete;
    case 'árboles caídos':
      return Icons.park;
    case 'fugas de agua':
      return Icons.water_drop;
    case 'señalización dañada':
      return Icons.signpost;
    case 'semáforos averiados':
      return Icons.traffic;
    case 'animales abandonados':
      return Icons.pets;
    case 'infraestructura deteriorada':
      return Icons.apartment;
    default:
      return Icons.report_problem;
  }
}
