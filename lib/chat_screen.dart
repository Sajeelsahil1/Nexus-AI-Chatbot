// lib/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_chat_bubble/chat_bubble.dart';
import 'package:alice_agent/assistant_service.dart'; // Updated import

// A data model for our messages
class Message {
  final String text;
  final bool isUser;

  Message({required this.text, required this.isUser});
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final _assistant = AssistantService();

  final List<Message> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // CHANGED: The initial greeting is added without automatically speaking it.
    _addAssistantMessage("Hello! I'm Alice, your personal agent. How can I help you today?");
  }

  // CHANGED: This method now only adds the message to the list.
  void _addAssistantMessage(String text) {
    setState(() {
      _messages.add(Message(text: text, isUser: false));
    });
  }

  Future<void> _handleSubmitted(String text) async {
    if (text.isEmpty) return;

    _textController.clear();
    setState(() {
      _messages.add(Message(text: text, isUser: true));
      _isLoading = true;
    });
    _scrollToBottom();

    final response = await _assistant.processCommand(text);

    setState(() {
      _messages.add(Message(text: response, isUser: false));
      _isLoading = false;
    });
    _scrollToBottom();
    
    // REMOVED: The automatic call to _assistant.speak() is gone.
  }
  
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // RENAMED: App title is now "Alice Agent"
        title: const Text("Alice Agent"),
        centerTitle: true,
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      // NEW: Added Center and Container for responsiveness on wide screens
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800), // Max width for chat view
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16.0),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    return _buildMessageBubble(message); // Use a helper for clarity
                  },
                ),
              ),
              if (_isLoading) _buildTypingIndicator(),
              _buildTextComposer(),
            ],
          ),
        ),
      ),
    );
  }

  // NEW: Helper widget to build message bubbles with conditional speaker icon
  Widget _buildMessageBubble(Message message) {
    // Assistant's message
    if (!message.isUser) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: ChatBubble(
              clipper: ChatBubbleClipper1(type: BubbleType.receiverBubble),
              backGroundColor: const Color(0xffE7E7ED),
              margin: const EdgeInsets.only(top: 10, bottom: 10),
              child: Text(message.text, style: const TextStyle(color: Colors.black)),
            ),
          ),
          // NEW: Speaker Icon Button
          IconButton(
            icon: Icon(Icons.volume_up, color: Colors.grey[600]),
            onPressed: () => _assistant.speak(message.text),
            tooltip: 'Read aloud',
          ),
        ],
      );
    }
    // User's message
    return ChatBubble(
      clipper: ChatBubbleClipper1(type: BubbleType.sendBubble),
      alignment: Alignment.topRight,
      margin: const EdgeInsets.only(top: 10, bottom: 10),
      backGroundColor: Colors.blue,
      child: Text(message.text, style: const TextStyle(color: Colors.white)),
    );
  }

  // NEW: Helper widget for the typing indicator
  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ChatBubble(
        clipper: ChatBubbleClipper1(type: BubbleType.receiverBubble),
        alignment: Alignment.topLeft,
        backGroundColor: const Color(0xffE7E7ED),
        child: const SizedBox(
          width: 45,
          height: 25,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildTextComposer() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                controller: _textController,
                onSubmitted: _handleSubmitted,
                decoration: const InputDecoration.collapsed(
                  hintText: "Send a message",
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: () => _handleSubmitted(_textController.text),
            color: Theme.of(context).primaryColor,
          ),
        ],
      ),
    );
  }
}