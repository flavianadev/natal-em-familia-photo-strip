import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

class SessionHeader extends StatelessWidget {
  const SessionHeader({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff174b3d), Color(0xff30765c)],
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _HeaderPattern())),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: 16,
                            color: Color(0xfff4cd8d),
                          ),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'PHOTO STRIP',
                              style: TextStyle(
                                color: Color(0xfff4cd8d),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Natal em Família',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: const Color(0xfffff5e4),
                              fontFamily: 'BerkshireSwash',
                              height: 1.15,
                            ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Três fotos, uma lembrança de Natal.',
                        style: TextStyle(
                          color: Color(0xffdcece1),
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ExcludeSemantics(
                  child: SvgPicture.asset(
                    'assets/brand/camera-natal.svg',
                    width: 80,
                    height: 80,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _HeaderPattern extends CustomPainter {
  const _HeaderPattern();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x227ed1a5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(
        Offset(size.width - 18, size.height + 40),
        42.0 + i * 19,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HeaderPattern oldDelegate) => false;
}

class SessionSectionHeading extends StatelessWidget {
  const SessionSectionHeading({
    super.key,
    required this.number,
    required this.title,
    required this.icon,
  });
  final String number;
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xffdcece1),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, size: 20, color: const Color(0xff23634f)),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          '$number · $title',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: const Color(0xff204c3d),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}
