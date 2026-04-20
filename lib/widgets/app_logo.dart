import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool circular;

  const AppLogo({super.key, this.size = 120, this.circular = true});

  @override
  Widget build(BuildContext context) {
    const Color dustyPink = Color(0xFFD291BC);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: dustyPink,
        shape: circular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circular ? null : BorderRadius.circular(size * 0.2),
        boxShadow: [
          BoxShadow(
            color: dustyPink.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: Text(
          'RM',
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.6,
            fontWeight: FontWeight.bold,
            fontFamily: 'Serif',
          ),
        ),
      ),
    );
  }
}
