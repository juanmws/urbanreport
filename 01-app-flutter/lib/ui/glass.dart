import 'dart:ui';

import 'package:flutter/material.dart';

import 'app_theme.dart';

class GlassTokens {
  final Color fill;
  final Color strokeHi;
  final Color strokeLo;
  final List<BoxShadow> shadow;

  const GlassTokens({
    required this.fill,
    required this.strokeHi,
    required this.strokeLo,
    required this.shadow,
  });

  static GlassTokens of(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (dark) {
      return GlassTokens(
        fill: Colors.white.withValues(alpha: 0.07),
        strokeHi: Colors.white.withValues(alpha: 0.28),
        strokeLo: Colors.white.withValues(alpha: 0.05),
        shadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      );
    }
    return GlassTokens(
      fill: Colors.white.withValues(alpha: 0.55),
      strokeHi: Colors.white.withValues(alpha: 0.95),
      strokeLo: Colors.white.withValues(alpha: 0.35),
      shadow: [
        BoxShadow(
          color: AppPalette.tinta.withValues(alpha: 0.10),
          blurRadius: 30,
          offset: const Offset(0, 14),
        ),
      ],
    );
  }
}

class AuroraBackground extends StatelessWidget {
  final Widget child;
  const AuroraBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final double glow = dark ? 0.34 : 0.30;

    Widget blob(AlignmentGeometry alignment, Color color, double size) {
      return Align(
        alignment: alignment,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [color.withValues(alpha: glow), color.withValues(alpha: 0)],
            ),
          ),
        ),
      );
    }

    final indigo = dark ? AppPalette.indigoClaro : AppPalette.indigo;
    final cian = dark ? AppPalette.cianClaro : AppPalette.cian;
    final magenta = dark ? AppPalette.magentaClaro : AppPalette.magenta;

    return DecoratedBox(
      decoration: BoxDecoration(color: scheme.surface),
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: Stack(
              fit: StackFit.expand,
              children: [
                blob(const Alignment(-1.4, -1.2), indigo, 420),
                blob(const Alignment(1.5, -0.4), magenta, 300),
                blob(const Alignment(1.3, 1.4), cian, 460),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  // Blur real del fondo; evitar en items de listas largas por rendimiento.
  final bool frosted;
  final VoidCallback? onTap;

  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 24,
    this.frosted = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = GlassTokens.of(context);

    Widget content = Container(
      decoration: BoxDecoration(
        color: t.fill,
        borderRadius: BorderRadius.circular(radius - 1.2),
      ),
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(radius - 1.2),
                onTap: onTap,
                child: Padding(padding: padding, child: child),
              ),
            ),
    );

    Widget bordered = Container(
      padding: const EdgeInsets.all(1.2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [t.strokeHi, t.strokeLo],
        ),
      ),
      child: content,
    );

    if (frosted) {
      bordered = ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: bordered,
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: t.shadow,
      ),
      child: bordered,
    );
  }
}

PreferredSizeWidget frostedAppBar(
  BuildContext context,
  String title, {
  List<Widget>? actions,
}) {
  final scheme = Theme.of(context).colorScheme;
  final dark = scheme.brightness == Brightness.dark;
  return AppBar(
    title: Text(title),
    actions: actions,
    flexibleSpace: ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          decoration: BoxDecoration(
            color: scheme.surface.withValues(alpha: dark ? 0.55 : 0.60),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withValues(alpha: dark ? 0.10 : 0.65),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class GlassDock extends StatelessWidget {
  final Widget child;
  const GlassDock({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final t = GlassTokens.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: t.shadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              padding: const EdgeInsets.all(1.2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [t.strokeHi, t.strokeLo],
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: t.fill,
                  borderRadius: BorderRadius.circular(26.8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26.8),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

EdgeInsets bodyPadding(
  BuildContext context, {
  double horizontal = 20,
  double extraTop = 12,
  double bottom = 24,
}) {
  final top = MediaQuery.of(context).padding.top + kToolbarHeight + extraTop;
  return EdgeInsets.fromLTRB(horizontal, top, horizontal, bottom);
}
