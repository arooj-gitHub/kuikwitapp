import 'package:flutter/material.dart';
import '../widgets/move_transfer_chat_dialog.dart';
import '../widgets/messages_more_filter_option.dart';
import '../transfer_chat.dart';

class ChatModalHelper {
  static void showTransferMoveOptionBottomSheet({
    required BuildContext context,
    required String? inboxId,
    required String? agentId,
    required bool isSalesDone,
    required VoidCallback onMoveToDone,
    required VoidCallback onMarkAsSalesDone,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return MoveTransferChatDialog(
          onTapClosedChat: () {
            Navigator.pop(context);
            onMoveToDone();
          },
          onTapTransferChat: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TransferChatScreen(
                  inboxId: inboxId,
                  agentId: agentId,
                ),
              ),
            );
          },
          onTapSalesDone: () {
            Navigator.pop(context);
            onMarkAsSalesDone();
          },
          isSalesDone: isSalesDone,
        );
      },
    );
  }

  static void showMoreOptionBottomSheet({
    required BuildContext context,
    required Function(String) onCannedResponseSelected,
    required Function(bool) onPrivateToggleChanged,
    required Function(String, dynamic) onMediaSelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return FilterMessageByMoreOptions(
          onCannedResponseSelected: onCannedResponseSelected,
          onPrivateToggleChanged: onPrivateToggleChanged,
          onMediaSelected: onMediaSelected,
        );
      },
    );
  }
}
