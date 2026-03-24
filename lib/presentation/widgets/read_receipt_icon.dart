import 'package:flutter/material.dart';

class ReadReceiptIcon extends StatelessWidget {
  final String? deliveryTimestamp;
  final String? receiptReadTimestamp;
  final double size;

  const ReadReceiptIcon({
    super.key,
    this.deliveryTimestamp,
    this.receiptReadTimestamp,
    this.size = 16,
  });

  @override
  Widget build(BuildContext context) {
    // Single tick: message sent (no delivery timestamp)
    if (deliveryTimestamp == null || deliveryTimestamp!.isEmpty) {
      return Icon(
        Icons.check,
        size: size,
        color: Colors.grey[400],
      );
    }

    // Double blue tick: message read (has read timestamp)
    if (receiptReadTimestamp != null && receiptReadTimestamp!.isNotEmpty) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.done_all,
            size: size,
            color: Colors.blue,
          ),
        ],
      );
    }

    // Double grey tick: message delivered (has delivery timestamp, no read timestamp)
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.done_all,
          size: size,
          color: Colors.grey[400],
        ),
      ],
    );
  }
}
