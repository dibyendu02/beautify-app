import 'package:flutter/material.dart';
import '../../models/chat/message.dart';
import 'message_reactions.dart';

class MessageActions extends StatelessWidget {
  final Message message;
  final bool isCurrentUser;
  final Function(String)? onReact;
  final Function(String)? onReply;
  final Function(String, String)? onEdit;
  final Function(String)? onDelete;
  final Function(String)? onForward;
  final VoidCallback? onCopy;

  const MessageActions({
    super.key,
    required this.message,
    required this.isCurrentUser,
    this.onReact,
    this.onReply,
    this.onEdit,
    this.onDelete,
    this.onForward,
    this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Quick reactions
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _quickReactionButton(context, '👍'),
                _quickReactionButton(context, '❤️'),
                _quickReactionButton(context, '😂'),
                _quickReactionButton(context, '😮'),
                _quickReactionButton(context, '😢'),
                GestureDetector(
                  onTap: () => _showReactionPicker(context),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(height: 1),
          
          // Action buttons
          _buildActionTile(
            icon: Icons.reply,
            title: 'Reply',
            onTap: () {
              Navigator.pop(context);
              onReply?.call(message.id);
            },
          ),
          
          if (message.type == MessageType.text && !message.isDeleted)
            _buildActionTile(
              icon: Icons.copy,
              title: 'Copy',
              onTap: onCopy,
            ),
          
          _buildActionTile(
            icon: Icons.forward,
            title: 'Forward',
            onTap: () {
              Navigator.pop(context);
              onForward?.call(message.id);
            },
          ),
          
          if (isCurrentUser && message.type == MessageType.text && !message.isDeleted)
            _buildActionTile(
              icon: Icons.edit,
              title: 'Edit',
              onTap: () => _showEditDialog(context),
            ),
          
          if (isCurrentUser)
            _buildActionTile(
              icon: Icons.delete,
              title: 'Delete',
              color: Colors.red,
              onTap: () => _showDeleteDialog(context),
            ),
          
          _buildActionTile(
            icon: Icons.info_outline,
            title: 'Info',
            onTap: () => _showMessageInfo(context),
          ),
          
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _quickReactionButton(BuildContext context, String emoji) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        onReact?.call(emoji);
      },
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.grey[50],
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.grey[200]!,
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            emoji,
            style: const TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    Color? color,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: color ?? Colors.grey[700],
      ),
      title: Text(
        title,
        style: TextStyle(
          color: color ?? Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      dense: true,
    );
  }

  void _showReactionPicker(BuildContext context) {
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => ReactionPicker(
        onReactionSelected: (emoji) => onReact?.call(emoji),
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    Navigator.pop(context);
    
    final controller = TextEditingController(text: message.content);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Message'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Message',
            border: OutlineInputBorder(),
          ),
          maxLines: null,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(context);
                onEdit?.call(message.id, controller.text.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    Navigator.pop(context);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Message'),
        content: const Text('Are you sure you want to delete this message?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onDelete?.call(message.id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete for me'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Delete for everyone - this would be a different method
              onDelete?.call(message.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete for everyone'),
          ),
        ],
      ),
    );
  }

  void _showMessageInfo(BuildContext context) {
    Navigator.pop(context);
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Message Info',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _buildInfoRow('Sent by', message.senderName),
            _buildInfoRow('Time', _formatDateTime(message.timestamp)),
            if (message.isEdited)
              _buildInfoRow('Edited', _formatDateTime(message.editedAt!)),
            _buildInfoRow('Status', message.status.toString().split('.').last),
            if (message.reactions.isNotEmpty)
              _buildInfoRow('Reactions', '${message.reactions.length}'),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    String timeString = '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';

    if (messageDate == today) {
      return 'Today at $timeString';
    } else if (messageDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday at $timeString';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} at $timeString';
    }
  }
}