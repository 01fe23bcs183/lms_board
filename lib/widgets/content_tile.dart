import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../models/content.dart';

/// List tile widget for displaying content items
class ContentTile extends StatelessWidget {
  final Content content;
  final VoidCallback onTap;

  const ContentTile({super.key, required this.content, required this.onTap});

  Color get _typeColor {
    switch (content.contentType) {
      case ContentType.pdf:
        return AppColors.pdf;
      case ContentType.video:
        return AppColors.video;
      case ContentType.youtube:
        return AppColors.youtube;
      case ContentType.url:
        return AppColors.url;
    }
  }

  IconData get _typeIcon {
    switch (content.contentType) {
      case ContentType.pdf:
        return Icons.picture_as_pdf;
      case ContentType.video:
        return Icons.play_circle_filled;
      case ContentType.youtube:
        return Icons.smart_display;
      case ContentType.url:
        return Icons.link;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _typeColor.withOpacity(0.3), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Type icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _typeColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(_typeIcon, color: _typeColor, size: 24),
                  ),
                ),
                const SizedBox(width: 16),

                // Content info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        content.title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _typeColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              content.contentType.displayName,
                              style: TextStyle(
                                color: _typeColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (content.formattedDuration != null) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.access_time,
                              size: 12,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              content.formattedDuration!,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                // Play/View button
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _typeColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
