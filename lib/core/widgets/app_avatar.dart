import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../constants/app_dimensions.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.radius = AppDimensions.avatarMd / 2,
  });

  final String? imageUrl;
  final String? name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initials = _initials(name);

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: imageUrl!,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            placeholder: (_, __) => _initialsWidget(initials),
            errorWidget: (_, __, ___) => _initialsWidget(initials),
          ),
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      child: _initialsWidget(initials),
    );
  }

  Widget _initialsWidget(String? initials) {
    if (initials != null) {
      return Text(
        initials,
        style: TextStyle(fontSize: radius * 0.8),
      );
    }
    return const Icon(Icons.person);
  }

  String? _initials(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parts = value.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return parts.first[0].toUpperCase();
  }
}
