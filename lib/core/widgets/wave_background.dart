import 'package:flutter/material.dart';
import '../constants/colors.dart';

/// Fundo com onda orgânica no topo, inspirado na prototipagem do Figma.
/// Use como background em telas de auth, splash e onboarding.
class WaveBackground extends StatelessWidget {
  final Widget child;
  final Color? waveColor;
  final Color? backgroundColor;
  final double waveHeight;

  const WaveBackground({
    super.key,
    required this.child,
    this.waveColor,
    this.backgroundColor,
    this.waveHeight = 280,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor ?? AppColors.cremeSuave,
      child: Stack(
        children: [
          // Onda do topo
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: _WaveClipper(),
              child: Container(
                height: waveHeight,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      waveColor ?? AppColors.coral,
                      (waveColor ?? AppColors.coral).withOpacity(0.85),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Segunda onda mais clara (efeito de camadas)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: _WaveClipperSecondary(),
              child: Container(
                height: waveHeight * 0.7,
                color: AppColors.pessegoMedio.withOpacity(0.6),
              ),
            ),
          ),
          // Conteúdo
          child,
        ],
      ),
    );
  }
}

/// Onda principal — curva suave descendo no centro
class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height * 0.7);

    // Curva orgânica usando bezier cúbico
    path.cubicTo(
      size.width * 0.25, size.height * 0.95,
      size.width * 0.5, size.height * 0.55,
      size.width * 0.75, size.height * 0.75,
    );

    path.cubicTo(
      size.width * 0.85, size.height * 0.85,
      size.width * 0.95, size.height * 0.7,
      size.width, size.height * 0.6,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Segunda onda — mais alta e suave, para efeito de profundidade
class _WaveClipperSecondary extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height * 0.6);

    path.quadraticBezierTo(
      size.width * 0.3, size.height * 0.9,
      size.width * 0.6, size.height * 0.7,
    );

    path.quadraticBezierTo(
      size.width * 0.85, size.height * 0.5,
      size.width, size.height * 0.65,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}