import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ResQMateLogo extends StatelessWidget {
  final double size;
  const ResQMateLogo({super.key, this.size = 88});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.shield_outlined, size: size, color: AppColors.navy),
          Positioned(
            top: size * 0.16,
            child: Container(
              width: size * 0.36,
              height: size * 0.36,
              decoration: const BoxDecoration(
                color: AppColors.red,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add, color: Colors.white, size: size * 0.24),
            ),
          ),
          Positioned(
            bottom: size * 0.16,
            child: Container(
              width: size * 0.72,
              height: size * 0.1,
              decoration: BoxDecoration(
                color: AppColors.green,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ResQMateWordmark extends StatelessWidget {
  final double fontSize;
  final bool lightMode;
  const ResQMateWordmark({
    super.key,
    this.fontSize = 26,
    this.lightMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        children: [
          TextSpan(
            text: 'ResQ',
            style: TextStyle(color: lightMode ? Colors.white : AppColors.navy),
          ),
          const TextSpan(
            text: 'Mate',
            style: TextStyle(color: AppColors.red),
          ),
        ],
      ),
    );
  }
}

class WaveAccentBar extends StatelessWidget {
  final double height;
  const WaveAccentBar({super.key, this.height = 96});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(painter: _WavePainter()),
    );
  }
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final redPaint = Paint()..color = AppColors.red;
    final greenPaint = Paint()..color = AppColors.green;
    final navyPaint = Paint()..color = AppColors.navy;

    final redPath = Path()
      ..moveTo(0, size.height * 0.15)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.0, size.width, size.height * 0.45)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(redPath, redPaint);

    final greenPath = Path()
      ..moveTo(0, size.height * 0.32)
      ..quadraticBezierTo(size.width * 0.48, size.height * 0.12, size.width, size.height * 0.62)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(greenPath, greenPaint);

    final navyPath = Path()
      ..moveTo(0, size.height * 0.5)
      ..quadraticBezierTo(size.width * 0.55, size.height * 0.28, size.width, size.height * 0.72)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(navyPath, navyPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
