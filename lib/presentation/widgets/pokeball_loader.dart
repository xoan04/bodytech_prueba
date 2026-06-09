import 'package:flutter/material.dart';

/// Loader animado estilo Pokéball (rotación + pulso).
class PokeballLoader extends StatefulWidget {
  const PokeballLoader({
    this.size = 56,
    this.message,
    super.key,
  });

  final double size;
  final String? message;

  @override
  State<PokeballLoader> createState() => _PokeballLoaderState();
}

class _PokeballLoaderState extends State<PokeballLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: 0.88 + (_controller.value * 0.12),
              child: Transform.rotate(
                angle: _controller.value * 0.8,
                child: child,
              ),
            );
          },
          child: CustomPaint(
            size: Size(widget.size, widget.size),
            painter: const _PokeballPainter(),
          ),
        ),
        if (widget.message != null) ...[
          const SizedBox(height: 16),
          Text(
            widget.message!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ],
    );
  }
}

class _PokeballPainter extends CustomPainter {
  const _PokeballPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final topPaint = Paint()..color = const Color(0xFFEE1515);
    final bottomPaint = Paint()..color = Colors.white;
    final strokePaint = Paint()
      ..color = const Color(0xFF222224)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.04;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.14159,
      3.14159,
      true,
      topPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0,
      3.14159,
      true,
      bottomPaint,
    );
    canvas.drawCircle(center, radius, strokePaint);
    canvas.drawLine(
      Offset(0, center.dy),
      Offset(size.width, center.dy),
      strokePaint,
    );

    final buttonRadius = radius * 0.22;
    canvas.drawCircle(center, buttonRadius, Paint()..color = Colors.white);
    canvas.drawCircle(center, buttonRadius, strokePaint);
    canvas.drawCircle(
      center,
      buttonRadius * 0.55,
      Paint()..color = const Color(0xFF222224),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
