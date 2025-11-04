import 'package:flutter/material.dart';
import 'package:heathy_app/services/api_service.dart'; // Import ApiService
import 'package:lottie/lottie.dart';

// Định nghĩa một tin nhắn (Giữ nguyên)
class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage(this.text, {this.isUser = true});
}

class ChatbotTab extends StatefulWidget {
  const ChatbotTab({super.key});

  @override
  State<ChatbotTab> createState() => _ChatbotTabState();
}

class _ChatbotTabState extends State<ChatbotTab> {
  // --- ĐÃ XÓA TẤT CẢ LOGIC CỦA GEMINI ---
  // Không cần _model, _chatSession, _apiKey nữa

  final ApiService _apiService = ApiService(); // Thêm ApiService
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  final List<ChatMessage> _messages = [];

  @override
  void initState() {
    super.initState();
    // Chỉ cần thêm tin nhắn chào mừng
    _messages.add(ChatMessage(
      "Xin chào! Tôi là Heathy Coach. Hãy hỏi tôi bất cứ điều gì về sức khỏe của bạn. "
      "Tôi đã xem hồ sơ của bạn để đưa ra lời khuyên tốt nhất.",
      isUser: false,
    ));
  }

  // Hàm gửi tin nhắn (ĐÃ CẬP NHẬT)
  Future<void> _sendMessage() async {
    final text = _textController.text;
    if (text.isEmpty) return;
    _textController.clear();

    setState(() {
      _messages.add(ChatMessage(text, isUser: true));
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      // --- THAY ĐỔI LOGIC ---
      // 1. Gửi tin nhắn tới Backend (Node.js)
      final response = await _apiService.sendMessageToBot(text);
      final responseText = response['reply']; // Lấy câu trả lời
      // ----------------------

      setState(() {
        if (responseText != null) {
          _messages.add(ChatMessage(responseText, isUser: false));
        }
      });
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage("Rất tiếc, tôi đang gặp lỗi: $e", isUser: false));
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Coach (Cá nhân hóa)'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return ChatBubble(message: message);
              },
            ),
          ),
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: Lottie.asset('lib/assets/heartbeat.json'),
                  ),
                  const SizedBox(width: 8),
                  const Text("Heathy Coach đang suy nghĩ..."),
                ],
              ),
            ),
          _buildTextInputArea(),
        ],
      ),
    );
  }

  Widget _buildTextInputArea() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              decoration: const InputDecoration(
                hintText: 'Hỏi AI Coach điều gì đó...',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            icon: const Icon(Icons.send),
            onPressed: _sendMessage,
            style: IconButton.styleFrom(
              backgroundColor: Colors.tealAccent,
              foregroundColor: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

// (Widget ChatBubble giữ nguyên, không thay đổi)
class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!message.isUser)
            const CircleAvatar(
              backgroundColor: Colors.tealAccent,
              child: Icon(Icons.smart_toy_rounded, color: Colors.black),
            ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: message.isUser
                    ? Colors.teal
                    : Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: SelectableText(
                message.text,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          if (message.isUser) const SizedBox(width: 8),
          if (message.isUser)
            const CircleAvatar(
              child: Icon(Icons.person),
            ),
        ],
      ),
    );
  }
}