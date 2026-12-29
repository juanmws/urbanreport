import 'package:flutter/material.dart';

import '../config.dart';
import '../models/report.dart';
import '../services/api_exception.dart';
import '../services/report_service.dart';
import '../services/session.dart';
import '../ui/glass.dart';
import '../ui/report_types.dart';
import '../ui/status_style.dart';
import '../widgets/report_map.dart';
import '../widgets/status_chip.dart';

String? nextStatusOf(String current) {
  const order = ['pendiente', 'en_proceso', 'resuelto'];
  final i = order.indexOf(current);
  if (i == -1 || i == order.length - 1) return null;
  return order[i + 1];
}

class ReportDetailScreen extends StatefulWidget {
  final ReportService reportService;
  final Session session;
  final int reportId;
  final Future<void> Function(Report report) onEdit;

  const ReportDetailScreen({
    super.key,
    required this.reportService,
    required this.session,
    required this.reportId,
    required this.onEdit,
  });

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  late Future<Report> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.reportService.detail(widget.reportId);
  }

  void _reload() {
    setState(() {
      _future = widget.reportService.detail(widget.reportId);
    });
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _advance(Report r) async {
    final next = nextStatusOf(r.status);
    if (next == null) return;
    try {
      await widget.reportService.changeStatus(r.id, next);
      if (!mounted) return;
      _reload();
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(e.message);
    }
  }

  Future<void> _edit(Report r) async {
    await widget.onEdit(r);
    if (mounted) _reload();
  }

  Future<void> _delete(Report r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar reporte'),
        content: const Text('Esta accion no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await widget.reportService.remove(r.id);
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: frostedAppBar(context, 'Detalle del reporte'),
      body: AuroraBackground(
        child: FutureBuilder<Report>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              final message = snapshot.error is ApiException
                  ? (snapshot.error as ApiException).message
                  : 'No se pudo cargar el reporte';
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: GlassPanel(child: Text(message, textAlign: TextAlign.center)),
                ),
              );
            }
            final r = snapshot.data!;
            return _buildDetail(r);
          },
        ),
      ),
    );
  }

  Widget _buildDetail(Report r) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final user = widget.session.user;
    final isOwner = user != null && user.id == r.userId;
    final isAdmin = user?.isAdmin ?? false;
    final canEdit = isOwner || isAdmin;
    final canDelete = isOwner || isAdmin;
    final next = nextStatusOf(r.status);

    return SingleChildScrollView(
      padding: bodyPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Image.network(
                  Config.absoluteUrl(r.photoUrl),
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    height: 220,
                    color: scheme.primary.withValues(alpha: 0.08),
                    child: Icon(iconForType(r.type), size: 56, color: scheme.primary),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: StatusChip(status: r.status),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(iconForType(r.type), size: 20, color: scheme.primary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(r.type, style: theme.textTheme.titleSmall),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(r.title, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(r.description, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _dataRow(Icons.person_outline, 'Autor', r.authorName ?? '-'),
                const SizedBox(height: 10),
                _dataRow(
                  Icons.my_location,
                  'Coordenadas',
                  '${r.latitude.toStringAsFixed(5)}, ${r.longitude.toStringAsFixed(5)}',
                ),
                if (r.addressRef != null && r.addressRef!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _dataRow(Icons.place_outlined, 'Referencia', r.addressRef!),
                ],
                const SizedBox(height: 14),
                ReportMap(latitude: r.latitude, longitude: r.longitude),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Historial de estados', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                if (r.history.isEmpty)
                  Text('Sin cambios de estado todavia', style: theme.textTheme.bodyMedium)
                else
                  ..._historyRows(r),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (canEdit || canDelete)
            Row(
              children: [
                if (canEdit) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _edit(r),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      label: const Text('Editar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                if (canDelete)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _delete(r),
                      icon: Icon(Icons.delete_outline, size: 20, color: scheme.error),
                      style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
                      label: const Text('Eliminar'),
                    ),
                  ),
              ],
            ),
          if (isAdmin)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _adminPanel(r, next),
            ),
        ],
      ),
    );
  }

  Widget _adminPanel(Report r, String? next) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;

    Widget step(String status) {
      final color = statusColor(status, brightness: brightness);
      final reached = kStatuses.indexOf(status) <= kStatuses.indexOf(r.status);
      return Expanded(
        child: Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: reached ? color : Colors.transparent,
                border: Border.all(color: color, width: 2),
                boxShadow: reached && status == r.status
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.5),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              statusLabel(status),
              style: theme.textTheme.labelSmall?.copyWith(
                color: reached ? color : scheme.onSurfaceVariant,
                fontWeight: status == r.status ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.verified_user_outlined, size: 18, color: scheme.secondary),
              const SizedBox(width: 8),
              Text('Gestion del estado', style: theme.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 16),
          Row(children: [for (final s in kStatuses) step(s)]),
          const SizedBox(height: 16),
          if (next != null)
            FilledButton.icon(
              onPressed: () => _advance(r),
              icon: const Icon(Icons.arrow_forward, size: 20),
              label: Text('Marcar como ${statusLabel(next)}'),
            )
          else
            Text(
              'Este reporte ya esta resuelto.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
        ],
      ),
    );
  }

  Widget _dataRow(IconData icon, String label, String value) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 10),
        SizedBox(
          width: 100,
          child: Text(label, style: theme.textTheme.labelMedium),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _historyRows(Report r) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    Widget dot(String status) => Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: statusColor(status, brightness: brightness),
        shape: BoxShape.circle,
      ),
    );

    return [
      for (final h in r.history)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: dot(h.newStatus),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${statusLabel(h.oldStatus)} a ${statusLabel(h.newStatus)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text('Por ${h.changedByName ?? 'sistema'}', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
    ];
  }
}
