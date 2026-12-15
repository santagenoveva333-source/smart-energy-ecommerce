import 'package:flutter/material.dart';
import '../theme/smart_energy_theme.dart';

class MarcaLogo extends StatelessWidget {
  final String marca;
  final bool seleccionado;
  final bool compacto;

  const MarcaLogo({
    super.key,
    required this.marca,
    this.seleccionado = false,
    this.compacto = false,
  });

  @override
  Widget build(BuildContext context) {
    final m = marca.toUpperCase().trim();
    final fg = seleccionado ? Colors.white : SmartEnergyColors.silver;
    final h = compacto ? 16.0 : 24.0;

    switch (m) {
      case 'APPLE':
        return CustomPaint(
          size: Size(h * 0.9, h),
          painter: _AppleLogoPainter(color: fg),
        );
      case 'XIAOMI':
        return Container(
          width: compacto ? 20 : 28,
          height: compacto ? 20 : 28,
          decoration: BoxDecoration(
            color: seleccionado
                ? Colors.white
                : const Color(0xFFFF6900),
            borderRadius: BorderRadius.circular(compacto ? 5 : 7),
          ),
          padding: EdgeInsets.all(compacto ? 3.5 : 5),
          child: CustomPaint(
            painter: _XiaomiMiPainter(
              color: seleccionado
                  ? SmartEnergyColors.cobalt
                  : Colors.white,
            ),
          ),
        );
      case 'MOTOROLA':
        return Container(
          width: compacto ? 20 : 28,
          height: compacto ? 20 : 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: seleccionado ? Colors.white : SmartEnergyColors.silver,
          ),
          padding: EdgeInsets.all(compacto ? 3 : 4),
          child: CustomPaint(
            painter: _MotorolaMPainter(
              color: seleccionado
                  ? SmartEnergyColors.cobalt
                  : SmartEnergyColors.bgDark,
            ),
          ),
        );
      case 'SAMSUNG':
        return Text(
          'SAMSUNG',
          style: TextStyle(
            color: fg,
            fontSize: compacto ? 9.5 : 12.5,
            fontWeight: FontWeight.w900,
            letterSpacing: compacto ? 0.6 : 1.3,
          ),
        );
      case 'HONOR':
        return Text(
          'HONOR',
          style: TextStyle(
            color: fg,
            fontSize: compacto ? 9.5 : 13,
            fontWeight: FontWeight.w800,
            letterSpacing: compacto ? 1.0 : 2.0,
          ),
        );
      case 'JBL':
        return Container(
          padding: EdgeInsets.symmetric(
              horizontal: compacto ? 5 : 8, vertical: compacto ? 2 : 3),
          decoration: BoxDecoration(
            color: seleccionado
                ? Colors.white
                : const Color(0xFFFF5500),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            'JBL',
            style: TextStyle(
              color: seleccionado ? SmartEnergyColors.cobalt : Colors.white,
              fontSize: compacto ? 10 : 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        );
      case 'SONY':
        return Text(
          'SONY',
          style: TextStyle(
            color: fg,
            fontSize: compacto ? 10.5 : 14,
            fontWeight: FontWeight.w800,
            letterSpacing: compacto ? 1.5 : 2.5,
            fontFamily: 'serif',
          ),
        );
      case 'NINTENDO':
        return Container(
          padding: EdgeInsets.symmetric(
              horizontal: compacto ? 5 : 8, vertical: compacto ? 1.5 : 3),
          decoration: BoxDecoration(
            border: Border.all(
              color: seleccionado ? Colors.white : const Color(0xFFE60012),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Nintendo',
            style: TextStyle(
              color: fg,
              fontSize: compacto ? 9 : 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        );
      case 'REDRAGON':
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.whatshot,
              size: compacto ? 12 : 16,
              color: seleccionado ? Colors.white : const Color(0xFFFF2E4C),
            ),
            const SizedBox(width: 2),
            Text(
              'REDRAGON',
              style: TextStyle(
                color: fg,
                fontSize: compacto ? 8.5 : 10.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
            ),
          ],
        );
      case 'GARMIN':
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              size: Size(compacto ? 9 : 12, compacto ? 9 : 12),
              painter: _TrianglePainter(
                color: seleccionado
                    ? Colors.white
                    : SmartEnergyColors.electricBlue,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              'GARMIN',
              style: TextStyle(
                color: fg,
                fontSize: compacto ? 9 : 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ],
        );
      case 'DJI':
        return Text(
          'DJI',
          style: TextStyle(
            color: fg,
            fontSize: compacto ? 12 : 16,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: 1.0,
          ),
        );
      case 'ASUS':
        return Text(
          'ASUS',
          style: TextStyle(
            color: fg,
            fontSize: compacto ? 10 : 13.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
          ),
        );
      case 'CORSAIR':
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sailing,
              size: compacto ? 12 : 15,
              color: seleccionado ? Colors.white : const Color(0xFFFFD400),
            ),
            const SizedBox(width: 3),
            Text(
              'CORSAIR',
              style: TextStyle(
                color: fg,
                fontSize: compacto ? 8.5 : 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ],
        );
      case 'HP':
        return Container(
          width: compacto ? 20 : 28,
          height: compacto ? 20 : 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: seleccionado
                ? Colors.white
                : const Color(0xFF0096D6),
          ),
          alignment: Alignment.center,
          child: Text(
            'hp',
            style: TextStyle(
              color: seleccionado ? SmartEnergyColors.cobalt : Colors.white,
              fontSize: compacto ? 11 : 15,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              height: 1.0,
            ),
          ),
        );
      case 'TP-LINK':
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.wifi_tethering,
              size: compacto ? 12 : 15,
              color: seleccionado ? Colors.white : const Color(0xFF4ACBD6),
            ),
            const SizedBox(width: 3),
            Text(
              'tp-link',
              style: TextStyle(
                color: fg,
                fontSize: compacto ? 9.5 : 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        );
      case 'LOGITECH':
        return RichText(
          text: TextSpan(
            style: TextStyle(
              color: fg,
              fontSize: compacto ? 10.5 : 13.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
            children: [
              const TextSpan(text: 'logi'),
              TextSpan(
                text: '.',
                style: TextStyle(
                  color: seleccionado
                      ? Colors.white
                      : SmartEnergyColors.cyanGlow,
                  fontSize: compacto ? 14 : 18,
                ),
              ),
            ],
          ),
        );
      case 'RAZER':
        return Text(
          'R Λ Z Ξ R',
          style: TextStyle(
            color: seleccionado ? Colors.white : const Color(0xFF44D62C),
            fontSize: compacto ? 8.5 : 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        );
      case 'XBOX':
        return Container(
          width: compacto ? 20 : 28,
          height: compacto ? 20 : 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: seleccionado ? Colors.white : const Color(0xFF107C10),
          ),
          alignment: Alignment.center,
          child: Text(
            'X',
            style: TextStyle(
              color: seleccionado ? SmartEnergyColors.cobalt : Colors.white,
              fontSize: compacto ? 12 : 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        );
      case 'INTEL':
        return Text(
          'intel.',
          style: TextStyle(
            color: seleccionado ? Colors.white : SmartEnergyColors.cyanGlow,
            fontSize: compacto ? 11 : 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        );
      case 'MSI':
        return Text(
          'msi',
          style: TextStyle(
            color: fg,
            fontSize: compacto ? 12 : 16,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: 1.0,
          ),
        );
      case 'KINGSTON':
        return Text(
          'Kingston',
          style: TextStyle(
            color: fg,
            fontSize: compacto ? 9.5 : 11.5,
            fontWeight: FontWeight.w900,
          ),
        );
      case 'SANDISK':
        return Text(
          'SanDisk',
          style: TextStyle(
            color: seleccionado ? Colors.white : const Color(0xFFE31837),
            fontSize: compacto ? 9.5 : 12,
            fontWeight: FontWeight.w900,
          ),
        );
      case 'CREALITY':
        return Text(
          'CREALITY',
          style: TextStyle(
            color: fg,
            fontSize: compacto ? 8.5 : 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        );
      default:
        final etiqueta = m.length > 10 ? m.substring(0, 10) : m;
        return Text(
          etiqueta,
          style: TextStyle(
            color: fg,
            fontSize: compacto ? 8.5 : 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        );
    }
  }
}

class _AppleLogoPainter extends CustomPainter {
  final Color color;
  _AppleLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final w = size.width;
    final h = size.height;

    // Leaf
    final leaf = Path()
      ..moveTo(w * 0.53, h * 0.24)
      ..quadraticBezierTo(w * 0.56, h * 0.06, w * 0.72, h * 0.03)
      ..quadraticBezierTo(w * 0.71, h * 0.21, w * 0.53, h * 0.24)
      ..close();
    canvas.drawPath(leaf, paint);

    // Body with iconic bite on right side
    final body = Path()
      ..moveTo(w * 0.50, h * 0.30)
      ..cubicTo(w * 0.36, h * 0.23, w * 0.14, h * 0.30, w * 0.12, h * 0.53)
      ..cubicTo(w * 0.10, h * 0.76, w * 0.26, h * 0.98, w * 0.40, h * 0.97)
      ..cubicTo(w * 0.45, h * 0.97, w * 0.47, h * 0.93, w * 0.52, h * 0.93)
      ..cubicTo(w * 0.57, h * 0.93, w * 0.59, h * 0.97, w * 0.65, h * 0.97)
      ..cubicTo(w * 0.77, h * 0.97, w * 0.87, h * 0.83, w * 0.90, h * 0.72)
      ..cubicTo(w * 0.76, h * 0.66, w * 0.74, h * 0.46, w * 0.88, h * 0.38)
      ..cubicTo(w * 0.81, h * 0.28, w * 0.67, h * 0.24, w * 0.50, h * 0.30)
      ..close();
    canvas.drawPath(body, paint);
  }

  @override
  bool shouldRepaint(covariant _AppleLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _XiaomiMiPainter extends CustomPainter {
  final Color color;
  _XiaomiMiPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final w = size.width;
    final h = size.height;
    final t = w * 0.17;

    // Left vertical bar of M
    canvas.drawRect(Rect.fromLTWH(0, h * 0.14, t, h * 0.74), paint);
    // Top bar of M with rounded right corner
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(0, h * 0.14, w * 0.68, t),
        topRight: Radius.circular(t),
      ),
      paint,
    );
    // Middle bar of M
    canvas.drawRect(Rect.fromLTWH(w * 0.26, h * 0.38, t, h * 0.50), paint);
    // Right leg of M
    canvas.drawRect(Rect.fromLTWH(w * 0.51, h * 0.28, t, h * 0.60), paint);
    // 'i' vertical bar
    canvas.drawRect(Rect.fromLTWH(w * 0.82, h * 0.14, t, h * 0.74), paint);
  }

  @override
  bool shouldRepaint(covariant _XiaomiMiPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _MotorolaMPainter extends CustomPainter {
  final Color color;
  _MotorolaMPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.14, h * 0.86)
      ..lineTo(w * 0.33, h * 0.12)
      ..lineTo(w * 0.50, h * 0.58)
      ..lineTo(w * 0.67, h * 0.12)
      ..lineTo(w * 0.86, h * 0.86)
      ..lineTo(w * 0.74, h * 0.86)
      ..quadraticBezierTo(w * 0.68, h * 0.50, w * 0.60, h * 0.50)
      ..quadraticBezierTo(w * 0.54, h * 0.50, w * 0.50, h * 0.74)
      ..quadraticBezierTo(w * 0.46, h * 0.50, w * 0.40, h * 0.50)
      ..quadraticBezierTo(w * 0.32, h * 0.50, w * 0.26, h * 0.86)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MotorolaMPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _TrianglePainter extends CustomPainter {
  final Color color;
  _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) =>
      oldDelegate.color != color;
}
