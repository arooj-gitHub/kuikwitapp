import 'package:flutter/material.dart';

class ChatRoomAppBarWidget extends StatelessWidget {
  final String? customerName;
  final String? customerPicture;
  final String? pageName;
  final bool isSalesDone;
  final bool isSearchMode;
  final VoidCallback onBack;
  final VoidCallback onSearchToggle;
  final VoidCallback onDetailsTap;
  final VoidCallback onMoreTap;

  const ChatRoomAppBarWidget({
    super.key,
    required this.customerName,
    required this.customerPicture,
    required this.pageName,
    required this.isSalesDone,
    required this.isSearchMode,
    required this.onBack,
    required this.onSearchToggle,
    required this.onDetailsTap,
    required this.onMoreTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      height: 56,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                GestureDetector(
                  onTap: onBack,
                  child: const Icon(
                    Icons.arrow_back,
                    color: Color(0xff272525),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFFE8E8E8),
                  backgroundImage: customerPicture != null && customerPicture!.isNotEmpty
                      ? NetworkImage(customerPicture!)
                      : const AssetImage('assets/images/male.png') as ImageProvider,
                  onBackgroundImageError: (_, __) {},
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        customerName ?? 'Unknown',
                        style: const TextStyle(
                          color: Color(0xff272525),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              pageName ?? "View details...",
                              style: const TextStyle(
                                color: Color(0xff838383),
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isSalesDone) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    size: 14,
                                    color: Colors.green.shade700,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Sale Done',
                                    style: TextStyle(
                                      color: Colors.green.shade700,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: onSearchToggle,
                child: Image.asset(
                  "assets/images/search.png",
                  height: 24,
                  width: 24,
                  color: isSearchMode ? const Color(0xFF4D1277) : null,
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: onDetailsTap,
                child: const Icon(Icons.info_outline, color: Color(0xff272525), size: 22),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: onMoreTap,
                child: const Icon(Icons.more_horiz, color: Color(0xff272525), size: 22),
              ),
            ],
          )
        ],
      ),
    );
  }
}
