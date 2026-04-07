import 'package:flutter/material.dart';

class UrlListItem extends StatelessWidget {
  final String url;
  final Animation<double> animation;
  final VoidCallback onDelete;
  final bool showDivider;

  const UrlListItem({
    super.key,
    required this.url,
    required this.animation,
    required this.onDelete,
    this.showDivider = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: CurvedAnimation(
        parent: animation,
        curve: Curves.easeOut,
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(-0.2, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOut,
        )),
        child: FadeTransition(
          opacity: animation,
          child: Column(
            children: [
              SizedBox(
                height: 48,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: const Color(0xFF30D158).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Center(
                          child: Text('▶', style: TextStyle(fontSize: 8, color: Color(0xFF30D158))),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _shortUrl(url),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      GestureDetector(
                        onTap: onDelete,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '×',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white.withOpacity(0.5),
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (showDivider)
                Divider(
                  height: 0.5,
                  thickness: 0.5,
                  color: Colors.white.withOpacity(0.08),
                  indent: 14,
                  endIndent: 14,
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _shortUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final params = uri.queryParameters;
      if (params.containsKey('v')) {
        return 'youtube.com/watch?v=${params['v']}';
      }
      return uri.host + uri.path;
    } catch (_) {
      return url;
    }
  }
}