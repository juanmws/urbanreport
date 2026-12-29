import 'package:flutter/material.dart';

import 'app_theme.dart';

const List<String> kStatuses = ['pendiente', 'en_proceso', 'resuelto'];

Color statusColor(String status, {Brightness brightness = Brightness.light}) {
  final dark = brightness == Brightness.dark;
  switch (status) {
    case 'pendiente':
      return dark ? AppPalette.pendienteOscuro : AppPalette.pendiente;
    case 'en_proceso':
      return dark ? AppPalette.enProcesoOscuro : AppPalette.enProceso;
    case 'resuelto':
      return dark ? AppPalette.resueltoOscuro : AppPalette.resuelto;
    default:
      return dark ? const Color(0xFFB4BDD6) : const Color(0xFF49527A);
  }
}

String statusLabel(String status) {
  switch (status) {
    case 'pendiente':
      return 'Pendiente';
    case 'en_proceso':
      return 'En proceso';
    case 'resuelto':
      return 'Resuelto';
    default:
      return status;
  }
}
