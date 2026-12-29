import '../models/report.dart';
import 'api_client.dart';
import 'image_format.dart';

class ReportService {
  final ApiClient _api;
  ReportService(this._api);

  Future<List<Report>> list({String? type, String? status, bool mine = false}) async {
    final params = <String, String>{};
    if (type != null && type.isNotEmpty) params['type'] = type;
    if (status != null && status.isNotEmpty) params['status'] = status;
    if (mine) params['mine'] = 'true';
    final query = params.isEmpty ? '' : '?${Uri(queryParameters: params).query}';
    final data = await _api.get('/api/reports$query');
    return (data as List).map((e) => Report.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Report> detail(int id) async {
    final data = await _api.get('/api/reports/$id');
    return Report.fromJson(data as Map<String, dynamic>);
  }

  Future<Report> create({
    required String type,
    required String title,
    required String description,
    required double latitude,
    required double longitude,
    String? addressRef,
    required List<int> photoBytes,
    required String photoFilename,
  }) async {
    final fields = {
      'type': type,
      'title': title,
      'description': description,
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      if (addressRef != null && addressRef.isNotEmpty) 'address_ref': addressRef,
    };
    final data = await _api.multipart('POST', '/api/reports',
        fields: fields,
        fileBytes: photoBytes,
        filename: photoFilename,
        contentType: imageMediaType(photoBytes));
    return Report.fromJson(data as Map<String, dynamic>);
  }

  Future<Report> update(
    int id, {
    required String type,
    required String title,
    required String description,
    String? addressRef,
    List<int>? photoBytes,
    String? photoFilename,
  }) async {
    final fields = {
      'type': type,
      'title': title,
      'description': description,
      'address_ref': ?addressRef,
    };
    final data = await _api.multipart('PUT', '/api/reports/$id',
        fields: fields,
        fileBytes: photoBytes,
        filename: photoFilename,
        contentType: photoBytes == null ? null : imageMediaType(photoBytes));
    return Report.fromJson(data as Map<String, dynamic>);
  }

  Future<void> remove(int id) async {
    await _api.delete('/api/reports/$id');
  }

  Future<Report> changeStatus(int id, String status) async {
    final data = await _api.patchJson('/api/reports/$id/status', {'status': status});
    return Report.fromJson(data as Map<String, dynamic>);
  }
}
