import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/report.dart';
import 'routes.dart';
import 'screens/create_report_screen.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/report_detail_screen.dart';
import 'services/auth_service.dart';
import 'services/media_sources.dart';
import 'services/report_service.dart';
import 'services/session.dart';
import 'services/user_service.dart';
import 'ui/app_theme.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class UrbanReportApp extends StatelessWidget {
  final Session session;
  final AuthService authService;
  final ReportService reportService;
  final UserService userService;
  final PhotoSource photoSource;
  final LocationSource locationSource;

  const UrbanReportApp({
    super.key,
    required this.session,
    required this.authService,
    required this.reportService,
    required this.userService,
    required this.photoSource,
    required this.locationSource,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: session),
        Provider.value(value: authService),
        Provider.value(value: reportService),
        Provider.value(value: userService),
        Provider<PhotoSource>.value(value: photoSource),
        Provider<LocationSource>.value(value: locationSource),
      ],
      child: MaterialApp(
        title: 'UrbanReport',
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey,
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const AuthGate(),
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.register:
        return MaterialPageRoute(
          builder: (ctx) => RegisterScreen(
            authService: ctx.read<AuthService>(),
            session: ctx.read<Session>(),
            onRegistered: () => Navigator.of(ctx).pop(),
          ),
        );
      case Routes.create:
        return MaterialPageRoute(
          builder: (ctx) => CreateReportScreen(
            reportService: ctx.read<ReportService>(),
            photoSource: ctx.read<PhotoSource>(),
            locationSource: ctx.read<LocationSource>(),
            onSaved: () => Navigator.of(ctx).pop(true),
          ),
        );
      case Routes.edit:
        final report = settings.arguments as Report;
        return MaterialPageRoute(
          builder: (ctx) => CreateReportScreen(
            reportService: ctx.read<ReportService>(),
            photoSource: ctx.read<PhotoSource>(),
            locationSource: ctx.read<LocationSource>(),
            existing: report,
            onSaved: () => Navigator.of(ctx).pop(true),
          ),
        );
      case Routes.detail:
        final id = settings.arguments as int;
        return MaterialPageRoute(
          builder: (ctx) => ReportDetailScreen(
            reportService: ctx.read<ReportService>(),
            session: ctx.read<Session>(),
            reportId: id,
            onEdit: (report) async {
              await Navigator.of(ctx).pushNamed(Routes.edit, arguments: report);
            },
          ),
        );
      default:
        return null;
    }
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    if (!session.isAuthenticated) {
      return LoginScreen(
        authService: context.read<AuthService>(),
        session: session,
        onLoggedIn: () {},
        onGoToRegister: () => Navigator.of(context).pushNamed(Routes.register),
      );
    }
    return const HomeShell();
  }
}
