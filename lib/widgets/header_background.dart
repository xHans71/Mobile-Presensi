import 'dart:io';
import 'package:flutter/material.dart';

class HeaderBackground extends StatelessWidget {
  final String bgColorId;
  final String bgPatternId;
  /// Path ke file gambar lokal (dari galeri, tersimpan di internal storage).
  /// Jika diisi dan file ada, gambar ini akan ditampilkan sebagai background
  /// menggantikan gradient & pola.
  final String? imagePath;

  const HeaderBackground({
    super.key,
    required this.bgColorId,
    required this.bgPatternId,
    this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    // Jika ada custom image dan file-nya memang ada, tampilkan sebagai background
    if (imagePath != null && imagePath!.isNotEmpty) {
      final imageFile = File(imagePath!);
      if (imageFile.existsSync()) {
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              imageFile,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _buildGradientBackground(),
            ),
            // Overlay gelap agar teks tetap terbaca
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.35),
                    Colors.black.withOpacity(0.55),
                  ],
                ),
              ),
            ),
          ],
        );
      }
    }

    // Default: gradient + pola
    return _buildGradientBackground();
  }

  Widget _buildGradientBackground() {
    return Stack(
      children: [
        _buildColor(bgColorId),
        if (bgPatternId != 'none')
          Positioned.fill(
            child: CustomPaint(
              painter: _getPatternPainter(bgPatternId),
            ),
          ),
      ],
    );
  }


  Widget _buildColor(String id) {
    List<Color> colors;
    switch (id) {
      case 'green':
        colors = [const Color(0xFF065F46), const Color(0xFF059669), const Color(0xFF34D399)];
        break;
      case 'purple':
        colors = [const Color(0xFF4C1D95), const Color(0xFF7C3AED), const Color(0xFF8B5CF6)];
        break;
      case 'orange':
        colors = [const Color(0xFF92400E), const Color(0xFFD97706), const Color(0xFFFBBF24)];
        break;
      case 'red':
        colors = [const Color(0xFF7F1D1D), const Color(0xFFDC2626), const Color(0xFFF87171)];
        break;
      case 'teal':
        colors = [const Color(0xFF0D9488), const Color(0xFF14B8A6), const Color(0xFF5EEAD4)];
        break;
      case 'indigo':
        colors = [const Color(0xFF3730A3), const Color(0xFF4F46E5), const Color(0xFF818CF8)];
        break;
      case 'pink':
        colors = [const Color(0xFF9D174D), const Color(0xFFDB2777), const Color(0xFFF472B6)];
        break;
      default: // blue
        colors = [const Color(0xFF1D4ED8), const Color(0xFF2563EB), const Color(0xFF06B6D4)];
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
    );
  }

  CustomPainter? _getPatternPainter(String id) {
    switch (id) {
      case 'dots': return _DotsPainter();
      case 'waves': return _WavesPainter();
      case 'grid': return _GridPainter();
      case 'diagonal': return _DiagonalPainter();
      case 'zigzag': return _ZigZagPainter();
      case 'bubbles': return _BubblesPainter();
      default: return null;
    }
  }
}

// Painters - Shared
class _DotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..style = PaintingStyle.fill;
    const spacing = 12.0;
    for (double i = 0; i < size.width; i += spacing) {
      for (double j = 0; j < size.height; j += spacing) {
        canvas.drawCircle(Offset(i, j), 1.5, paint);
      }
    }
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WavesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final path = Path();
    for (int i = 0; i < 4; i++) {
      path.reset();
      double y = (i + 1) * (size.height / 5);
      path.moveTo(0, y);
      path.quadraticBezierTo(size.width * 0.25, y - 20, size.width * 0.5, y);
      path.quadraticBezierTo(size.width * 0.75, y + 20, size.width, y);
      canvas.drawPath(path, paint);
    }
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    const spacing = 20.0;
    for (double i = 0; i < size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double j = 0; j < size.height; j += spacing) {
      canvas.drawLine(Offset(0, j), Offset(size.width, j), paint);
    }
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DiagonalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    const spacing = 15.0;
    for (double i = -size.height; i < size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i + size.height, size.height), paint);
    }
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ZigZagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    const spacing = 15.0;
    final path = Path();
    for (double j = 0; j < size.height; j += spacing) {
      path.reset();
      path.moveTo(0, j);
      for (double i = 0; i < size.width; i += 20) {
        path.lineTo(i + 10, j + 10);
        path.lineTo(i + 20, j);
      }
      canvas.drawPath(path, paint);
    }
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BubblesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..style = PaintingStyle.fill;
    final bubbles = [
      {'x': 0.1, 'y': 0.2, 'r': 15.0},
      {'x': 0.4, 'y': 0.6, 'r': 25.0},
      {'x': 0.7, 'y': 0.3, 'r': 20.0},
      {'x': 0.9, 'y': 0.7, 'r': 35.0},
      {'x': 0.2, 'y': 0.8, 'r': 12.0},
      {'x': 0.6, 'y': 0.1, 'r': 18.0},
    ];
    for (var b in bubbles) {
      canvas.drawCircle(Offset((b['x'] as double) * size.width, (b['y'] as double) * size.height), b['r'] as double, paint);
    }
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
