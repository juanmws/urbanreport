import 'package:flutter/material.dart';

import '../services/api_exception.dart';
import '../services/user_service.dart';
import '../ui/app_theme.dart';
import '../ui/glass.dart';
import '../ui/status_style.dart';

class ProfileScreen extends StatefulWidget {
  final UserService userService;
  final VoidCallback onLogout;
  final int refreshSignal;

  const ProfileScreen({
    super.key,
    required this.userService,
    required this.onLogout,
    this.refreshSignal = 0,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<(Profile, List<RankingEntry>)> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSignal != widget.refreshSignal) {
      setState(() {
        _future = _load();
      });
    }
  }

  Future<(Profile, List<RankingEntry>)> _load() async {
    final results = await Future.wait([
      widget.userService.me(),
      widget.userService.ranking(),
    ]);
    return (results[0] as Profile, results[1] as List<RankingEntry>);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: frostedAppBar(context, 'Mi perfil'),
      body: AuroraBackground(
        child: FutureBuilder<(Profile, List<RankingEntry>)>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              final message = snapshot.error is ApiException
                  ? (snapshot.error as ApiException).message
                  : 'No se pudo cargar el perfil';
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: GlassPanel(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(message, textAlign: TextAlign.center),
                        const SizedBox(height: 14),
                        FilledButton(
                          onPressed: () => setState(() {
                            _future = _load();
                          }),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            final profile = snapshot.data!.$1;
            final ranking = snapshot.data!.$2;
            return _buildContent(profile, ranking);
          },
        ),
      ),
    );
  }

  Widget _buildContent(Profile profile, List<RankingEntry> ranking) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;

    return SingleChildScrollView(
      padding: bodyPadding(context, bottom: 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppPalette.indigo, AppPalette.cian],
                ),
              ),
              child: CircleAvatar(
                radius: 34,
                backgroundColor: scheme.surfaceContainerLow,
                child: Text(
                  profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?',
                  style: theme.textTheme.headlineMedium?.copyWith(color: scheme.primary),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Text(profile.name, style: theme.textTheme.headlineSmall)),
          const SizedBox(height: 2),
          Center(child: Text(profile.email, style: theme.textTheme.bodyMedium)),
          if (profile.role == 'admin') ...[
            const SizedBox(height: 10),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.secondary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: scheme.secondary.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified_user_outlined, size: 14, color: scheme.secondary),
                    const SizedBox(width: 6),
                    Text(
                      'Administrador',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          GlassPanel(
            frosted: true,
            child: Column(
              children: [
                Text(
                  '${profile.points}',
                  style: theme.textTheme.displayMedium?.copyWith(color: scheme.primary),
                ),
                Text('puntos', style: theme.textTheme.labelMedium),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _counter('Pendientes', profile.reports.pendiente,
                        statusColor('pendiente', brightness: brightness)),
                    _counter('En proceso', profile.reports.enProceso,
                        statusColor('en_proceso', brightness: brightness)),
                    _counter('Resueltos', profile.reports.resuelto,
                        statusColor('resuelto', brightness: brightness)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text('Top 10 ciudadanos', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          GlassPanel(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Column(
              children: [
                for (final e in ranking.asMap().entries) ...[
                  if (e.key > 0)
                    Divider(height: 1, indent: 56, color: scheme.outlineVariant.withValues(alpha: 0.4)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    child: Row(
                      children: [
                        _rankBadge(e.key + 1),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(e.value.name, style: theme.textTheme.bodyLarge),
                        ),
                        Text(
                          '${e.value.points} pts',
                          style: theme.textTheme.titleSmall?.copyWith(color: scheme.primary),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout, size: 20),
            label: const Text('Cerrar sesion'),
          ),
        ],
      ),
    );
  }

  Widget _rankBadge(int position) {
    final scheme = Theme.of(context).colorScheme;
    final highlighted = position <= 3;
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: highlighted
            ? scheme.primary.withValues(alpha: 0.15)
            : scheme.onSurface.withValues(alpha: 0.06),
        border: highlighted
            ? Border.all(color: scheme.primary.withValues(alpha: 0.45))
            : null,
      ),
      child: Text(
        '$position',
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: highlighted ? scheme.primary : scheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _counter(String label, int value, Color color) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          '$value',
          style: theme.textTheme.headlineSmall?.copyWith(color: color),
        ),
        const SizedBox(height: 2),
        Text(label, style: theme.textTheme.labelMedium),
      ],
    );
  }
}
