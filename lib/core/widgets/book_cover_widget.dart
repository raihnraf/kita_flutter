import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

class BookCoverWidget extends StatelessWidget {
  const BookCoverWidget({
    required this.titleInitial,
    this.coverUrl,
    this.width,
    this.height,
    this.borderRadius = 12,
    super.key,
  });

  final String titleInitial;
  final String? coverUrl;
  final double? width;
  final double? height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final hasCover = coverUrl != null && coverUrl!.isNotEmpty;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: hasCover ? AppColors.surfaceContainer : AppColors.secondary,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasCover
          ? CachedNetworkImage(
              imageUrl: coverUrl!,
              fit: BoxFit.cover,
              placeholder: (context, url) => _buildInitial(context),
              errorWidget: (context, url, error) => _buildInitial(context),
            )
          : _buildInitial(context),
    );
  }

  Widget _buildInitial(BuildContext context) {
    return Center(
      child: Text(
        titleInitial,
        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: AppColors.onPrimary,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
