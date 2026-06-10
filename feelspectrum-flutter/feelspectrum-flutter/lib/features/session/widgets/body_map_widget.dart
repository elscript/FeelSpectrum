import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class BodyMapWidget extends StatelessWidget {
  final String selectedZone;
  final ValueChanged<String> onZoneSelected;

  const BodyMapWidget({
    super.key,
    required this.selectedZone,
    required this.onZoneSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 280,
      child: Stack(
        children: [
          CustomPaint(
            size: const Size(140, 280),
            painter: _BodyPainter(selectedZone: selectedZone),
          ),
          // Tap zones
          _buildZoneTap('Голова', const Offset(70, 32), 26),
          _buildZoneTap('Горло', const Offset(70, 76), 16),
          _buildZoneTap('Грудь', const Rect.fromLTWH(44, 88, 52, 56)),
          _buildZoneTap('Живот', const Rect.fromLTWH(44, 148, 52, 48)),
        ],
      ),
    );
  }

  Widget _buildZoneTap(String zone, dynamic shape, [double radius = 0]) {
    if (shape is Offset) {
      return Positioned(
        left: shape.dx - radius,
        top: shape.dy - radius,
        child: GestureDetector(
          onTap: () => onZoneSelected(zone),
          child: Container(
            width: radius * 2,
            height: radius * 2,
            color: Colors.transparent,
          ),
        ),
      );
    } else {
      final rect = shape as Rect;
      return Positioned(
        left: rect.left,
        top: rect.top,
        child: GestureDetector(
          onTap: () => onZoneSelected(zone),
          child: Container(
            width: rect.width,
            height: rect.height,
            color: Colors.transparent,
          ),
        ),
      );
    }
  }
}

class _BodyPainter extends CustomPainter {
  final String selectedZone;
  _BodyPainter({required this.selectedZone});

  @override
  void paint(Canvas canvas, Size size) {
    final normalFill = AppTheme.accent.withOpacity(0.12);
    final selectedFill = AppTheme.accent.withOpacity(0.30);
    final normalBorder = AppTheme.border;
    final selectedBorder = AppTheme.accent2;

    void drawZone(String zone, VoidCallback draw) {
      final isSelected = selectedZone == zone;
      final paint = Paint()
        ..color = isSelected ? selectedFill : normalFill
        ..style = PaintingStyle.fill;
      final borderPaint = Paint()
        ..color = isSelected ? selectedBorder : normalBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 1.5 : 0.5;
      draw();
    }

    // Head
    {
      final isSelected = selectedZone == 'Голова';
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(70, 32), width: 52, height: 52),
        Paint()
          ..color = (isSelected ? selectedFill : normalFill)
          ..style = PaintingStyle.fill,
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(70, 32), width: 52, height: 52),
        Paint()
          ..color = (isSelected ? selectedBorder : normalBorder)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 1.5 : 0.5,
      );
      _drawLabel(canvas, 'Голова', const Offset(70, 35));
    }

    // Neck
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          const Rect.fromLTWH(56, 60, 28, 14), const Radius.circular(6)),
      Paint()
        ..color = AppTheme.accent.withOpacity(0.07)
        ..style = PaintingStyle.fill,
    );

    // Throat
    {
      final isSelected = selectedZone == 'Горло';
      canvas.drawOval(
        const Rect.fromLTWH(55, 68, 30, 20),
        Paint()
          ..color = (isSelected ? selectedFill : normalFill.withOpacity(0.18))
          ..style = PaintingStyle.fill,
      );
      canvas.drawOval(
        const Rect.fromLTWH(55, 68, 30, 20),
        Paint()
          ..color = (isSelected ? selectedBorder : normalBorder)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 1.5 : 0.5,
      );
      _drawLabel(canvas, 'Горло', const Offset(70, 82));
    }

    // Arms
    final armPaint = Paint()
      ..color = AppTheme.accent.withOpacity(0.07)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          const Rect.fromLTWH(20, 92, 20, 52), const Radius.circular(8)),
      armPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          const Rect.fromLTWH(100, 92, 20, 52), const Radius.circular(8)),
      armPaint,
    );

    // Chest
    {
      final isSelected = selectedZone == 'Грудь';
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(44, 90, 52, 54), const Radius.circular(10)),
        Paint()
          ..color = (isSelected ? selectedFill : normalFill)
          ..style = PaintingStyle.fill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(44, 90, 52, 54), const Radius.circular(10)),
        Paint()
          ..color = (isSelected ? selectedBorder : normalBorder)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 1.5 : 0.5,
      );
      _drawLabel(canvas, 'Грудь', const Offset(70, 120));
    }

    // Belly
    {
      final isSelected = selectedZone == 'Живот';
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(44, 148, 52, 46), const Radius.circular(10)),
        Paint()
          ..color = (isSelected
              ? AppTheme.calmGreen.withOpacity(0.25)
              : AppTheme.calmGreen.withOpacity(0.10))
          ..style = PaintingStyle.fill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(44, 148, 52, 46), const Radius.circular(10)),
        Paint()
          ..color = (isSelected
              ? AppTheme.calmGreen
              : AppTheme.calmGreen.withOpacity(0.3))
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 1.5 : 0.5,
      );
      _drawLabel(canvas, 'Живот', const Offset(70, 175));
    }

    // Legs
    final legPaint = Paint()
      ..color = AppTheme.accent.withOpacity(0.07)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          const Rect.fromLTWH(46, 198, 18, 68), const Radius.circular(8)),
      legPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          const Rect.fromLTWH(76, 198, 18, 68), const Radius.circular(8)),
      legPaint,
    );
  }

  void _drawLabel(Canvas canvas, String text, Offset center) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 10,
          color: AppTheme.textMuted,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_BodyPainter old) => old.selectedZone != selectedZone;
}
