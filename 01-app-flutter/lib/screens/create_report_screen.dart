import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../config.dart';
import '../models/report.dart';
import '../services/api_exception.dart';
import '../services/media_sources.dart';
import '../services/report_service.dart';
import '../ui/glass.dart';
import '../ui/report_types.dart';
import '../widgets/report_map.dart';

class CreateReportScreen extends StatefulWidget {
  final ReportService reportService;
  final PhotoSource photoSource;
  final LocationSource locationSource;
  final VoidCallback onSaved;
  final Report? existing;

  const CreateReportScreen({
    super.key,
    required this.reportService,
    required this.photoSource,
    required this.locationSource,
    required this.onSaved,
    this.existing,
  });

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _address = TextEditingController();

  String? _type;
  PickedPhoto? _photo;
  double? _latitude;
  double? _longitude;
  bool _loading = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _type = e.type;
      _title.text = e.title;
      _description.text = e.description;
      _address.text = e.addressRef ?? '';
      _latitude = e.latitude;
      _longitude = e.longitude;
    } else {
      _fetchLocation();
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _fetchLocation() async {
    final loc = await widget.locationSource.current();
    if (!mounted || loc == null) return;
    setState(() {
      _latitude = loc.latitude;
      _longitude = loc.longitude;
    });
  }

  Future<void> _pickPhoto({required bool fromCamera}) async {
    final photo = await widget.photoSource.pick(fromCamera: fromCamera);
    if (!mounted || photo == null) return;
    setState(() => _photo = photo);
  }

  void _snack(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_type == null) return _snack('Selecciona un tipo de reporte');
    if (!_isEdit && _photo == null) return _snack('La foto es obligatoria');
    if (_latitude == null || _longitude == null) {
      return _snack('No se pudo obtener la ubicacion');
    }

    setState(() => _loading = true);
    try {
      if (_isEdit) {
        await widget.reportService.update(
          widget.existing!.id,
          type: _type!,
          title: _title.text.trim(),
          description: _description.text.trim(),
          addressRef: _address.text.trim(),
          photoBytes: _photo?.bytes,
          photoFilename: _photo?.filename,
        );
      } else {
        await widget.reportService.create(
          type: _type!,
          title: _title.text.trim(),
          description: _description.text.trim(),
          latitude: _latitude!,
          longitude: _longitude!,
          addressRef: _address.text.trim(),
          photoBytes: _photo!.bytes,
          photoFilename: _photo!.filename,
        );
      }
      if (!mounted) return;
      widget.onSaved();
    } on ApiException catch (e) {
      if (!mounted) return;
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: frostedAppBar(context, _isEdit ? 'Editar reporte' : 'Nuevo reporte'),
      body: AuroraBackground(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: bodyPadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Que quieres reportar?', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        key: const Key('create_type'),
                        initialValue: _type,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Tipo de reporte'),
                        borderRadius: BorderRadius.circular(16),
                        dropdownColor: theme.colorScheme.surfaceContainerLow,
                        items: kReportTypes
                            .map(
                              (t) => DropdownMenuItem<String>(
                                value: t,
                                child: Text(t, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _type = v),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        key: const Key('create_title'),
                        controller: _title,
                        decoration: const InputDecoration(labelText: 'Titulo'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'El titulo es obligatorio'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        key: const Key('create_description'),
                        controller: _description,
                        maxLines: 3,
                        decoration: const InputDecoration(labelText: 'Descripcion'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'La descripcion es obligatoria'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        key: const Key('create_address'),
                        controller: _address,
                        decoration: const InputDecoration(
                          labelText: 'Direccion de referencia (opcional)',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                GlassPanel(child: _buildPhotoSection()),
                const SizedBox(height: 14),
                GlassPanel(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: _buildLocationSection(),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEdit ? 'Guardar cambios' : 'Guardar reporte'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget preview;
    if (_photo != null) {
      preview = Image.memory(
        Uint8List.fromList(_photo!.bytes),
        height: 160,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox(
          height: 160,
          child: Center(child: Text('Sin vista previa')),
        ),
      );
    } else if (_isEdit) {
      preview = Image.network(
        Config.absoluteUrl(widget.existing!.photoUrl),
        height: 160,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox(
          height: 160,
          child: Center(child: Text('Sin vista previa')),
        ),
      );
    } else {
      preview = SizedBox(
        height: 160,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_a_photo_outlined,
              size: 32,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 8),
            Text('Sin foto seleccionada', style: theme.textTheme.bodyMedium),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Foto', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.06),
              border: Border.all(
                color: scheme.primary.withValues(alpha: 0.25),
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: preview,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickPhoto(fromCamera: true),
                icon: const Icon(Icons.photo_camera_outlined, size: 20),
                label: const Text('Camara'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickPhoto(fromCamera: false),
                icon: const Icon(Icons.photo_outlined, size: 20),
                label: const Text('Galeria'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLocationSection() {
    final theme = Theme.of(context);
    final hasLocation = _latitude != null && _longitude != null;
    final text = hasLocation
        ? 'Lat ${_latitude!.toStringAsFixed(5)}, Lng ${_longitude!.toStringAsFixed(5)}'
        : 'Obteniendo ubicacion...';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.my_location, size: 20, color: theme.colorScheme.secondary),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
            TextButton(onPressed: _fetchLocation, child: const Text('Actualizar')),
          ],
        ),
        if (hasLocation) ...[
          const SizedBox(height: 6),
          ReportMap(
            latitude: _latitude!,
            longitude: _longitude!,
            height: 170,
            onTap: (lat, lng) => setState(() {
              _latitude = lat;
              _longitude = lng;
            }),
          ),
          const SizedBox(height: 8),
          Text(
            'Toca el mapa para ajustar el punto exacto.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
