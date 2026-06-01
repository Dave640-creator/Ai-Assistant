import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../models/message.dart';

class MessageBubble extends StatelessWidget {
  final Message message;

  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: Row(
        mainAxisAlignment: message.isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            _buildAvatar(false),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: message.isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: message.isUser
                        ? const Color(0xFF7C3AED)
                        : const Color(0xFF111827),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(message.isUser ? 16 : 4),
                      bottomRight: Radius.circular(message.isUser ? 4 : 16),
                    ),
                    border: message.isUser
                        ? null
                        : Border.all(color: Colors.white10, width: 1),
                  ),
                  child: message.isUser
                      ? Text(
                          message.content,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 15, height: 1.4),
                        )
                      : _buildMarkdownContent(context),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatTime(message.timestamp),
                  style: const TextStyle(
                      color: Colors.white24, fontSize: 11),
                ),
              ],
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            _buildAvatar(true),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatar(bool isUser) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isUser
            ? const Color(0xFF7C3AED).withOpacity(0.3)
            : const Color(0xFF00E5FF).withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isUser
              ? const Color(0xFF7C3AED).withOpacity(0.5)
              : const Color(0xFF00E5FF).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Icon(
        isUser ? Icons.person_outline : Icons.auto_awesome,
        size: 16,
        color: isUser ? const Color(0xFF7C3AED) : const Color(0xFF00E5FF),
      ),
    );
  }

  Widget _buildMarkdownContent(BuildContext context) {
    return MarkdownBody(
      data: message.content,
      styleSheet: MarkdownStyleSheet(
        p: const TextStyle(
            color: Colors.white, fontSize: 15, height: 1.5),
        code: const TextStyle(
          color: Color(0xFF00E5FF),
          backgroundColor: Color(0xFF0A0E1A),
          fontSize: 13,
          fontFamily: 'monospace',
        ),
        codeblockDecoration: BoxDecoration(
          color: const Color(0xFF0A0E1A),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white12, width: 1),
        ),
        codeblockPadding: const EdgeInsets.all(12),
        blockquoteDecoration: BoxDecoration(
          color: const Color(0xFF7C3AED).withOpacity(0.1),
          border: const Border(
              left: BorderSide(color: Color(0xFF7C3AED), width: 3)),
        ),
        h1: const TextStyle(
            color: Color(0xFF00E5FF),
            fontSize: 20,
            fontWeight: FontWeight.bold),
        h2: const TextStyle(
            color: Color(0xFF00E5FF),
            fontSize: 17,
            fontWeight: FontWeight.bold),
        h3: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold),
        strong: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold),
        em: const TextStyle(
            color: Colors.white70, fontStyle: FontStyle.italic),
        listBullet: const TextStyle(color: Color(0xFF00E5FF)),
        a: const TextStyle(color: Color(0xFF00E5FF)),
      ),
      builders: {
        'code': CodeBlockBuilder(context),
      },
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class CodeBlockBuilder extends MarkdownElementBuilder {
  final BuildContext context;
  CodeBlockBuilder(this.context);

  @override
  Widget? visitElementAfter(element, TextStyle? preferredStyle) {
    if (element.tag == 'code' && element.attributes.containsKey('class')) {
      final code = element.textContent;
      final lang = element.attributes['class']
              ?.replaceFirst('language-', '') ??
          '';

      return Stack(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0A0E1A),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white12, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (lang.isNotEmpty) ...[
                  Text(lang,
                      style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
                          letterSpacing: 1)),
                  const SizedBox(height: 8),
                ],
                Text(code,
                    style: const TextStyle(
                        color: Color(0xFF00E5FF),
                        fontSize: 13,
                        fontFamily: 'monospace',
                        height: 1.5)),
              ],
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: code));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Code copied!'),
                    duration: Duration(seconds: 1),
                    backgroundColor: Color(0xFF00E5FF),
                  ),
                );
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.copy, size: 12, color: Colors.white54),
                    SizedBox(width: 4),
                    Text('Copy',
                        style: TextStyle(
                            color: Colors.white54, fontSize: 11)),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }
    return null;
  }
}
