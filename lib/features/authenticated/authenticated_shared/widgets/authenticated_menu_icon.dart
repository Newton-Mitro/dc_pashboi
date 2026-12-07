import 'package:flutter/material.dart';
import 'package:pashboi/features/authenticated/authenticated_shared/widgets/base64_image_widget.dart';

class AuthenticatedMenuIcon extends StatelessWidget {
  const AuthenticatedMenuIcon({
    super.key,
    required this.base64Icon,
    required this.fallbackIcon,
    required this.color,
    required this.size,
  });

  final String? base64Icon;
  final IconData fallbackIcon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final encodedIcon = base64Icon?.trim();
    if (encodedIcon == null || encodedIcon.isEmpty) {
      return Icon(fallbackIcon, color: color, size: size);
    }

    return SizedBox(
      width: size,
      height: size,
      child: Base64ImageWidget(
        base64String: encodedIcon,
        fit: BoxFit.contain,
        cacheSize: size.ceil(),
        placeholder: Icon(fallbackIcon, color: color, size: size),
      ),
    );
  }
}
