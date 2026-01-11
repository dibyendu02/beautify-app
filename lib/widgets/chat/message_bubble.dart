import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/chat/message.dart';
import '../../utils/time_utils.dart';
import 'message_reactions.dart';
import 'message_actions.dart';

class MessageBubble extends StatefulWidget {
  final Message message;
  final bool isCurrentUser;
  final bool showAvatar;
  final bool showTimestamp;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Function(String)? onReact;
  final Function(String)? onReply;
  final Function(String, String)? onEdit;
  final Function(String)? onDelete;
  final Function(String)? onForward;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isCurrentUser,
    this.showAvatar = true,
    this.showTimestamp = true,
    this.onTap,
    this.onLongPress,
    this.onReact,
    this.onReply,
    this.onEdit,
    this.onDelete,
    this.onForward,
  });

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> with TickerProviderStateMixin {
  bool _showActions = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onLongPress: () {
        _handleLongPress();
        widget.onLongPress?.call();
      },
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisAlignment: widget.isCurrentUser 
                    ? MainAxisAlignment.end 
                    : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (!widget.isCurrentUser && widget.showAvatar) ...[
                    _buildAvatar(),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Column(
                      crossAxisAlignment: widget.isCurrentUser 
                          ? CrossAxisAlignment.end 
                          : CrossAxisAlignment.start,
                      children: [
                        if (widget.message.replyToMessage != null)
                          _buildReplyPreview(),
                        _buildMessageContent(),
                        if (widget.message.hasReactions)
                          MessageReactions(
                            reactions: widget.message.reactions,
                            onReactionTap: widget.onReact,
                          ),
                        if (widget.showTimestamp)
                          _buildTimestamp(),
                      ],
                    ),
                  ),
                  if (widget.isCurrentUser && widget.showAvatar) ...[
                    const SizedBox(width: 8),
                    _buildAvatar(),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey[300]!, width: 1),
      ),
      child: ClipOval(
        child: widget.message.senderAvatar != null
            ? CachedNetworkImage(
                imageUrl: widget.message.senderAvatar!,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.person, size: 16, color: Colors.grey),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.person, size: 16, color: Colors.grey),
                ),
              )
            : Container(
                color: Colors.grey[200],
                child: const Icon(Icons.person, size: 16, color: Colors.grey),
              ),
      ),
    );
  }

  Widget _buildReplyPreview() {
    final replyMessage = widget.message.replyToMessage!;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(
            color: widget.isCurrentUser ? Colors.white : Theme.of(context).primaryColor,
            width: 3,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            replyMessage.senderName,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: widget.isCurrentUser ? Colors.white70 : Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            replyMessage.displayContent,
            style: TextStyle(
              fontSize: 12,
              color: widget.isCurrentUser ? Colors.white70 : Colors.grey[600],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildMessageContent() {
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.75,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: widget.isCurrentUser 
            ? Theme.of(context).primaryColor
            : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(widget.isCurrentUser ? 16 : 4),
          bottomRight: Radius.circular(widget.isCurrentUser ? 4 : 16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.message.isDeleted)
            _buildDeletedMessage()
          else
            _buildMessageByType(),
          if (widget.message.isEdited)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'edited',
                style: TextStyle(
                  fontSize: 10,
                  color: widget.isCurrentUser 
                      ? Colors.white.withOpacity(0.7)
                      : Colors.grey[500],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDeletedMessage() {
    return Text(
      'This message was deleted',
      style: TextStyle(
        fontSize: 14,
        color: widget.isCurrentUser 
            ? Colors.white.withOpacity(0.7)
            : Colors.grey[500],
        fontStyle: FontStyle.italic,
      ),
    );
  }

  Widget _buildMessageByType() {
    switch (widget.message.type) {
      case MessageType.text:
        return _buildTextMessage();
      case MessageType.image:
        return _buildImageMessage();
      case MessageType.video:
        return _buildVideoMessage();
      case MessageType.audio:
        return _buildAudioMessage();
      case MessageType.file:
        return _buildFileMessage();
      case MessageType.location:
        return _buildLocationMessage();
      case MessageType.contact:
        return _buildContactMessage();
      case MessageType.voice_note:
        return _buildVoiceNoteMessage();
      case MessageType.sticker:
        return _buildStickerMessage();
      case MessageType.system:
        return _buildSystemMessage();
    }
  }

  Widget _buildTextMessage() {
    return SelectableText(
      widget.message.content,
      style: TextStyle(
        fontSize: 14,
        color: widget.isCurrentUser ? Colors.white : Colors.black87,
      ),
    );
  }

  Widget _buildImageMessage() {
    final imageUrl = widget.message.metadata?['url'] ?? widget.message.content;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            width: 200,
            height: 150,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              width: 200,
              height: 150,
              color: Colors.grey[200],
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => Container(
              width: 200,
              height: 150,
              color: Colors.grey[200],
              child: const Icon(Icons.error),
            ),
          ),
        ),
        if (widget.message.content.isNotEmpty && widget.message.content != imageUrl)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              widget.message.content,
              style: TextStyle(
                fontSize: 14,
                color: widget.isCurrentUser ? Colors.white : Colors.black87,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildVideoMessage() {
    return Container(
      width: 200,
      height: 150,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(
            Icons.play_circle_filled,
            color: Colors.white,
            size: 48,
          ),
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                widget.message.metadata?['duration'] ?? '0:00',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioMessage() {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: widget.isCurrentUser 
            ? Colors.white.withOpacity(0.2)
            : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.audiotrack,
            color: widget.isCurrentUser ? Colors.white : Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Audio Message',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: widget.isCurrentUser ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  widget.message.metadata?['duration'] ?? '0:00',
                  style: TextStyle(
                    fontSize: 10,
                    color: widget.isCurrentUser ? Colors.white70 : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileMessage() {
    final fileName = widget.message.metadata?['fileName'] ?? 'File';
    final fileSize = widget.message.metadata?['fileSize'] ?? '0 KB';
    
    return Container(
      width: 200,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: widget.isCurrentUser 
            ? Colors.white.withOpacity(0.2)
            : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.insert_drive_file,
            color: widget.isCurrentUser ? Colors.white : Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: widget.isCurrentUser ? Colors.white : Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  fileSize,
                  style: TextStyle(
                    fontSize: 10,
                    color: widget.isCurrentUser ? Colors.white70 : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationMessage() {
    return Container(
      width: 200,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.location_on,
            color: Colors.red,
            size: 32,
          ),
          Positioned(
            bottom: 8,
            child: Text(
              'Location',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactMessage() {
    final contactName = widget.message.metadata?['name'] ?? 'Contact';
    final contactPhone = widget.message.metadata?['phone'] ?? '';
    
    return Container(
      width: 200,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: widget.isCurrentUser 
            ? Colors.white.withOpacity(0.2)
            : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.person,
            color: widget.isCurrentUser ? Colors.white : Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contactName,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: widget.isCurrentUser ? Colors.white : Colors.black87,
                  ),
                ),
                if (contactPhone.isNotEmpty)
                  Text(
                    contactPhone,
                    style: TextStyle(
                      fontSize: 10,
                      color: widget.isCurrentUser ? Colors.white70 : Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceNoteMessage() {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: widget.isCurrentUser 
            ? Colors.white.withOpacity(0.2)
            : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.mic,
            color: widget.isCurrentUser ? Colors.white : Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                // Waveform visualization could go here
                Expanded(
                  child: Container(
                    height: 20,
                    child: CustomPaint(
                      painter: WaveformPainter(
                        color: widget.isCurrentUser ? Colors.white : Colors.grey[600]!,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  widget.message.metadata?['duration'] ?? '0:00',
                  style: TextStyle(
                    fontSize: 10,
                    color: widget.isCurrentUser ? Colors.white70 : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickerMessage() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
      ),
      child: CachedNetworkImage(
        imageUrl: widget.message.content,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          color: Colors.grey[200],
          child: const Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (context, url, error) => Container(
          color: Colors.grey[200],
          child: const Icon(Icons.error),
        ),
      ),
    );
  }

  Widget _buildSystemMessage() {
    return Text(
      widget.message.content,
      style: TextStyle(
        fontSize: 12,
        color: Colors.grey[600],
        fontStyle: FontStyle.italic,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildTimestamp() {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            TimeUtils.formatMessageTime(widget.message.timestamp),
            style: TextStyle(
              fontSize: 10,
              color: widget.isCurrentUser 
                  ? Colors.white.withOpacity(0.7)
                  : Colors.grey[500],
            ),
          ),
          if (widget.isCurrentUser) ...[
            const SizedBox(width: 4),
            Icon(
              _getStatusIcon(),
              size: 12,
              color: Colors.white.withOpacity(0.7),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getStatusIcon() {
    switch (widget.message.status) {
      case MessageStatus.sending:
        return Icons.schedule;
      case MessageStatus.sent:
        return Icons.check;
      case MessageStatus.delivered:
        return Icons.done_all;
      case MessageStatus.read:
        return Icons.done_all;
      case MessageStatus.failed:
        return Icons.error_outline;
    }
  }

  void _handleLongPress() {
    HapticFeedback.mediumImpact();
    _animationController.forward().then((_) {
      _animationController.reverse();
    });
    
    _showMessageActions();
  }

  void _showMessageActions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => MessageActions(
        message: widget.message,
        isCurrentUser: widget.isCurrentUser,
        onReact: widget.onReact,
        onReply: widget.onReply,
        onEdit: widget.onEdit,
        onDelete: widget.onDelete,
        onForward: widget.onForward,
        onCopy: () {
          Clipboard.setData(ClipboardData(text: widget.message.content));
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Message copied to clipboard')),
          );
        },
      ),
    );
  }
}

class WaveformPainter extends CustomPainter {
  final Color color;

  WaveformPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final heights = [0.3, 0.7, 0.4, 0.8, 0.5, 0.6, 0.9, 0.3, 0.7];
    final barWidth = size.width / heights.length;

    for (int i = 0; i < heights.length; i++) {
      final x = i * barWidth + barWidth / 2;
      final height = size.height * heights[i];
      final y1 = (size.height - height) / 2;
      final y2 = y1 + height;

      canvas.drawLine(Offset(x, y1), Offset(x, y2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}