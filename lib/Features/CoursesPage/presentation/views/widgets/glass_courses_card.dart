import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:teachercourse/constants.dart';

class GlassCoursesCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final String? thumbnailUrl;

  final VoidCallback? onDelete;

  const GlassCoursesCard({
    Key? key,
    required this.title,
    required this.value,
    required this.icon,
    this.thumbnailUrl,
    this.onDelete,
  }) : super(key: key);

  String _normalizeUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    var u = url.trim();
    if (u.startsWith('http://127.0.0.1')) {
      u = u.replaceFirst('http://127.0.0.1', 'http://10.0.2.2');
    } else if (u.startsWith('http://localhost')) {
      u = u.replaceFirst('http://localhost', 'http://10.0.2.2');
    }
    return u;
  }

  Widget _buildImage(BuildContext context) {
    final normalized = _normalizeUrl(thumbnailUrl);

    if (normalized.isEmpty) {
      return Container(
        color: Colors.white.withOpacity(0.12),
        child: const Icon(Icons.image, color: Colors.white),
      );
    }

    return Image.network(
      normalized,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: Colors.white.withOpacity(0.10),
          alignment: Alignment.center,
          child: const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          ),
        );
      },
      errorBuilder: (_, __, ___) => Container(
        color: Colors.white.withOpacity(0.12),
        alignment: Alignment.center,
        child: const Icon(Icons.broken_image, color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              height: AppConstants.deviceHeight(context) * .14,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(-5, 20),
                  ),
                ],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      bottomLeft: Radius.circular(20),
                    ),
                    child: SizedBox(
                      width: AppConstants.deviceWidth(context) * 0.3,
                      height: double.infinity,
                      child: _buildImage(context),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                value,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Icon(icon, color: Colors.yellow),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),

          if (onDelete != null)
            Positioned(
              top: 8,
              right: 8,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onDelete,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.35),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24, width: 1),
                    ),
                    child: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
