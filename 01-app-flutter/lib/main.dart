import 'package:flutter/material.dart';

import 'app.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/media_sources.dart';
import 'services/report_service.dart';
import 'services/session.dart';
import 'services/user_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final session = Session();
  await session.load();

  final apiClient = ApiClient(tokenProvider: () => session.token);
  apiClient.onUnauthorized = () {
    session.clear();
    navigatorKey.currentState?.popUntil((route) => route.isFirst);
  };

  runApp(UrbanReportApp(
    session: session,
    authService: AuthService(apiClient),
    reportService: ReportService(apiClient),
    userService: UserService(apiClient),
    photoSource: ImagePickerPhotoSource(),
    locationSource: GeolocatorLocationSource(),
  ));
}
