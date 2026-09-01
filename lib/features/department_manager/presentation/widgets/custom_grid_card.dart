import 'package:flutter/material.dart';
import 'base64_image_widget.dart';

class CustomGridCard extends StatefulWidget {
  final String title;
  final String imageBase64;
  final IconData fallbackIcon;
  final VoidCallback onTap;

  const CustomGridCard({
    super.key,
    required this.title,
    required this.imageBase64,
    required this.fallbackIcon,
    required this.onTap,
  });

  @override
  State<CustomGridCard> createState() => _CustomGridCardState();
}

class _CustomGridCardState extends State<CustomGridCard> {
  double _scale = 1.0;
  
  // Warm theme color constant
  static const Color _warmPrimary = Color(0xFFD84315);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.95),
      onTapUp: (_) {
        setState(() => _scale = 1.0);
        Future.delayed(const Duration(milliseconds: 100), widget.onTap);
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: _warmPrimary.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // 1. الصورة كخلفية كاملة
              Positioned.fill(
                child: Base64ImageWidget(
                  base64String: widget.imageBase64,
                  fallbackIcon: widget.fallbackIcon,
                  iconSize: 60,
                ),
              ),
              // 2. تدرج لوني دافئ ناعم من الأسفل لجعل النص مقروءاً
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _warmPrimary.withOpacity(0.85),
                        Colors.transparent,
                        Colors.transparent,
                      ],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                ),
              ),
              // 3. النص والأيقونة في الأسفل
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          widget.title,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}