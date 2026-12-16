import 'dart:io' show Platform;

import 'package:flutter/material.dart';

/// Enhanced MessageBar widget with support for product details and replies
class MessageBar extends StatefulWidget {
  final bool replying;
  final String replyingTo;
  final List<Widget> actions;
  final Widget Function(VoidCallback)? productWidget;

  // Colors
  final Color replyWidgetColor;
  final Color replyIconColor;
  final Color replyCloseColor;
  final Color messageBarColor;
  final Color? backgroundSendIconColor;
  final Color iconsColor;
  final Color fillColor;
  final Color sendButtonColor;

  // Layout
  final EdgeInsetsGeometry paddingTextAndSendButton;
  final EdgeInsetsGeometry contentPadding;

  // Content
  final String messageBarHintText;
  final Widget? sendIcon;
  final TextStyle messageBarHintStyle;
  final TextStyle messageBarTextStyle;

  // Callbacks
  final ValueChanged<String>? onTextChanged;
  final ValueChanged<String>? onSend;
  final VoidCallback? onTapCloseReply;

  const MessageBar({
    Key? key,
    this.replying = false,
    this.replyingTo = "",
    this.paddingTextAndSendButton = const EdgeInsets.only(left: 16),
    this.actions = const [],
    this.productWidget,
    this.replyWidgetColor = const Color(0xffF4F4F5),
    this.replyIconColor = Colors.blue,
    this.replyCloseColor = Colors.black12,
    this.iconsColor = Colors.white,
    this.sendIcon,
    this.backgroundSendIconColor,
    this.messageBarColor = const Color(0xffF4F4F5),
    this.sendButtonColor = Colors.blue,
    this.contentPadding = const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
    this.messageBarHintText = "Type your message here",
    this.messageBarHintStyle = const TextStyle(fontSize: 16),
    this.messageBarTextStyle = const TextStyle(fontSize: 16),
    this.onTextChanged,
    this.onSend,
    this.onTapCloseReply,
    this.fillColor = Colors.white,
  }) : super(key: key);

  @override
  State<MessageBar> createState() => _MessageBarState();
}

class _MessageBarState extends State<MessageBar> {
  late final TextEditingController _textController;
  late bool _showProductPreview;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _showProductPreview = widget.productWidget != null;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (widget.replying) _buildReplyHeader(),
          Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom / 2),
            child: _buildMessageInputArea(),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyHeader() {
    return Column(
      children: [
        Container(
          color: widget.replyWidgetColor,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Row(
            children: [
              Icon(Icons.reply, color: widget.replyIconColor, size: 24),
              Expanded(
                child: Text(
                  'رد : ${widget.replyingTo}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              InkWell(
                onTap: widget.onTapCloseReply,
                child: Icon(Icons.close, color: widget.replyCloseColor, size: 24),
              ),
            ],
          ),
        ),
        Container(height: 1, color: Colors.grey.shade300),
      ],
    );
  }

  Widget _buildMessageInputArea() {
    final radius = _shouldShowProductPreview ? 12.0 : 30.0;

    return Container(
      color: widget.messageBarColor,
      padding: _getPlatformPadding(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          ...widget.actions,
          Expanded(
            child: Column(
              children: [
                if (_shouldShowProductPreview)
                  widget.productWidget!(() => setState(() => _showProductPreview = false)),
                TextField(
                  controller: _textController,
                  keyboardType: TextInputType.multiline,
                  style: widget.messageBarTextStyle,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 1,
                  maxLines: 6,
                  onChanged: widget.onTextChanged,
                  decoration: InputDecoration(
                    hintText: widget.messageBarHintText,
                    hintMaxLines: 1,
                    hintStyle: widget.messageBarHintStyle,
                    contentPadding: widget.contentPadding,
                    fillColor: widget.fillColor,
                    filled: true,
                    enabledBorder: _getInputBorder(radius),
                    focusedBorder: _getInputBorder(radius),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: widget.paddingTextAndSendButton,
            child: IconButton(
              style: IconButton.styleFrom(
                backgroundColor: widget.backgroundSendIconColor,
              ),
              icon: widget.sendIcon ?? Icon(Icons.send, color: widget.iconsColor, size: 28),
              onPressed: _handleSendMessage,
            ),
          ),
        ],
      ),
    );
  }

  InputBorder _getInputBorder(double radius) {
    return OutlineInputBorder(
      borderRadius: _shouldShowProductPreview
          ? const BorderRadius.only(
              bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12))
          : BorderRadius.circular(radius),
      borderSide: _shouldShowProductPreview
          ? BorderSide.none
          : BorderSide(
              color: Theme.of(context).brightness == Brightness.dark ? Colors.black26 : Colors.grey,
              width: 0.2),
    );
  }

  EdgeInsets _getPlatformPadding() {
    return Platform.isAndroid
        ? const EdgeInsets.all(5)
        : EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(context).height * 0.01,
            vertical: MediaQuery.sizeOf(context).height * 0.01,
          );
  }

  void _handleSendMessage() {
    final message = _textController.text.trim();
    if (_shouldShowProductPreview) {
      setState(() => _showProductPreview = false);
    }
    if (message.isNotEmpty) {
      widget.onSend?.call(message);
      _textController.clear();
    }
  }

  bool get _shouldShowProductPreview => widget.productWidget != null && _showProductPreview;
}
