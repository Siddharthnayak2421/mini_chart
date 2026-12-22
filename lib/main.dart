
import 'package:flutter/material.dart';

void main() {
  runApp(const MiniChatApp());
}

class MiniChatApp extends StatelessWidget {
  const MiniChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mini Chat',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
      ),
      home: const ChatScreen(),
    );
  }
}

// Message model
class Message {
  String sender;
  String english;
  String telugu;
  bool translated;

  Message({
    required this.sender,
    required this.english,
    required this.telugu,
    this.translated = false,
  });
}

// Chat screen
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => ChatScreenState();
}

class ChatScreenState extends State<ChatScreen> {
  final TextEditingController controller =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  final List<Message> messages = [
    Message(
      sender: 'Ravi',
      english: 'Good morning!',
      telugu: 'శుభోదయం!',
    ),
    Message(
      sender: 'Me',
      english: 'How are you?',
      telugu: 'మీరు ఎలా ఉన్నారు?',
    ),
    Message(
      sender: 'Ravi',
      english: 'I am fine, thank you.',
      telugu: 'నేను బాగున్నాను, ధన్యవాదాలు.',
    ),
    Message(
      sender: 'Ravi',
      english: 'Are you coming to the meeting?',
      telugu: 'మీరు సమావేశానికి వస్తున్నారా?',
    ),
    Message(
      sender: 'Me',
      english: 'Yes, I will be there at 10.',
      telugu: 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.',
    ),
  ];

  void sendMessage() {
    String text = controller.text.trim();

    if (text.isEmpty) return;

    setState(() {
      messages.add(
        Message(
          sender: 'Me',
          english: text,
          telugu: '',
        ),
      );
    });

    controller.clear();

   WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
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
        title: const Text('Mini Chat'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return ChatBubble(
                  message: messages[index],
                  onTranslate: () {
                    setState(() {
                      messages[index].translated =
                          !messages[index].translated;
                    });
                  },
                );
              },
            ),
          ),
          MessageInput(
            controller: controller,
            onSend: sendMessage,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }
}

// Individual chat bubble widget
class ChatBubble extends StatelessWidget {
  final Message message;
  final VoidCallback onTranslate;

  const ChatBubble({
    super.key,
    required this.message,
    required this.onTranslate,
  });

  @override
  Widget build(BuildContext context) {
    bool isMe = message.sender == 'Me';

    return Align(
      alignment:
          isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: isMe ? Colors.blue[100] : Colors.grey[300],
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.sender,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              message.translated
                  ? message.telugu
                  : message.english,
            ),
            if (message.telugu.isNotEmpty)
              TextButton(
                onPressed: onTranslate,
                child: Text(
                  message.translated ? 'English' : 'Translate',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Message input widget
class MessageInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const MessageInput({
    super.key,
    required this.controller,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Type a message...',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (value) => onSend(),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onSend,
            child: const Text('Send')
            ),
        ],
      ),
    );
  }
}
