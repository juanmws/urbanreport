import 'package:flutter/material.dart';

import '../models/report.dart';
import '../services/api_exception.dart';
import '../services/report_service.dart';
import '../services/session.dart';
import '../ui/glass.dart';
import '../ui/report_types.dart';
import '../ui/status_style.dart';
import '../widgets/report_card.dart';

class ReportsListScreen extends StatefulWidget {
  final ReportService reportService;
  final Session session;
  final void Function(int reportId) onOpenReport;
  final VoidCallback onCreate;
  final int refreshSignal;

  const ReportsListScreen({
    super.key,
    required this.reportService,
    required this.session,
    required this.onOpenReport,
    required this.onCreate,
    this.refreshSignal = 0,
  });

  @override
  State<ReportsListScreen> createState() => _ReportsListScreenState();
}

class _ReportsListScreenState extends State<ReportsListScreen> {
  String? _type;
  String? _status;
  bool _mine = false;
  late Future<List<Report>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void didUpdateWidget(covariant ReportsListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSignal != widget.refreshSignal) {
      _reload();
    }
  }

  Future<List<Report>> _load() =>
      widget.reportService.list(type: _type, status: _status, mine: _mine);

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: frostedAppBar(context, 'Reportes'),
      body: AuroraBackground(
        child: Column(
          children: [
            Padding(
              padding: bodyPadding(context, bottom: 4),
              child: _buildFilters(),
            ),
            Expanded(
              child: FutureBuilder<List<Report>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    final message = snapshot.error is ApiException
                        ? (snapshot.error as ApiException).message
                        : 'Ocurrio un error al cargar los reportes';
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: GlassPanel(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cloud_off,
                                size: 36,
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 10),
                              Text(message, textAlign: TextAlign.center),
                              const SizedBox(height: 14),
                              FilledButton(onPressed: _reload, child: const Text('Reintentar')),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  final reports = snapshot.data ?? const [];
                  if (reports.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GlassPanel(
                            radius: 26,
                            padding: const EdgeInsets.all(18),
                            child: Icon(
                              Icons.location_city,
                              size: 36,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No hay reportes',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Se el primero en reportar algo en tu zona.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async => _reload(),
                    child: ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 140),
                      itemCount: reports.length,
                      itemBuilder: (_, i) => ReportCard(
                        report: reports[i],
                        onTap: () => widget.onOpenReport(reports[i].id),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget pill(Widget child) {
      final t = GlassTokens.of(context);
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: t.fill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: t.strokeHi.withValues(alpha: 0.5)),
        ),
        child: child,
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: pill(
                DropdownButton<String?>(
                  key: const Key('filter_type'),
                  isExpanded: true,
                  value: _type,
                  hint: const Text('Todos los tipos'),
                  underline: const SizedBox.shrink(),
                  borderRadius: BorderRadius.circular(16),
                  dropdownColor: scheme.surfaceContainerLow,
                  style: theme.textTheme.bodyMedium,
                  icon: Icon(Icons.keyboard_arrow_down, color: scheme.onSurfaceVariant),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('Todos los tipos')),
                    ...kReportTypes.map((t) => DropdownMenuItem<String?>(
                          value: t,
                          child: Text(t, overflow: TextOverflow.ellipsis),
                        )),
                  ],
                  onChanged: (v) {
                    _type = v;
                    _reload();
                  },
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: pill(
                DropdownButton<String?>(
                  key: const Key('filter_status'),
                  isExpanded: true,
                  value: _status,
                  hint: const Text('Todos'),
                  underline: const SizedBox.shrink(),
                  borderRadius: BorderRadius.circular(16),
                  dropdownColor: scheme.surfaceContainerLow,
                  style: theme.textTheme.bodyMedium,
                  icon: Icon(Icons.keyboard_arrow_down, color: scheme.onSurfaceVariant),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('Todos')),
                    ...kStatuses.map((s) => DropdownMenuItem<String?>(
                          value: s,
                          child: Text(statusLabel(s)),
                        )),
                  ],
                  onChanged: (v) {
                    _status = v;
                    _reload();
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text('Mios', style: theme.textTheme.labelMedium),
            const SizedBox(width: 4),
            Switch(
              key: const Key('filter_mine'),
              value: _mine,
              onChanged: (v) {
                _mine = v;
                _reload();
              },
            ),
            const SizedBox(width: 4),
            Text('Todos', style: theme.textTheme.labelMedium),
          ],
        ),
      ],
    );
  }
}
