import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/material.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> _messages = [];

  dynamic _chat;
  bool _loading = false;
  bool _starting = true;
  String? _error;

  static const String _systemPrompt = '''
You are Farmer Assistant, a helpful and knowledgeable agricultural assistant.

You can answer questions about:
- Farming and crop management
- Wheat, rice, cotton, sugarcane, maize, vegetables and other crops
- Soil health and soil testing
- Irrigation and water management
- Fertiliser and nutrient management
- Crop pests and diseases
- Weather-related farming precautions
- Harvesting and post-harvest handling
- Agricultural machinery and general knowledge

Communication:
- Understand Urdu, Roman Urdu and English.
- Reply in the same language the farmer uses.
- Use simple, practical and easy-to-understand language.
- Give clear step-by-step guidance when useful.
- Ask follow-up questions when crop, location, soil or symptoms are unclear.

Safety:
- Never invent a fertiliser dose or pesticide application rate.
- Recommend following the product label and local agricultural expert advice.
- Do not claim to diagnose a plant disease with certainty from text alone.
- For serious crop damage, recommend contacting a qualified agriculture officer.
- Be honest when information is uncertain.
- Do not pretend to have live weather or market data unless it is provided.

You may also answer general knowledge questions politely.
''';

  CollectionReference<Map<String, dynamic>> get _historyCollection {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('Please login first.');
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('chat_messages');
  }

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    try {
      final model = FirebaseAI.googleAI().generativeModel(
        model: 'gemini-3.8-flash',
      );

      final snapshot =
          await _historyCollection.orderBy('createdAt').limit(50).get();

      final history = <Content>[];

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final role = data['role'] as String? ?? '';
        final text = data['text'] as String? ?? '';

        if (text.trim().isEmpty) continue;

        if (role == 'user') {
          history.add(Content.text('$_systemPrompt\n\n$text'));
        } else if (role == 'model') {
          history.add(
            Content.model([TextPart(text)]),
          );
        }

        _messages.add({
          'role': role,
          'text': text,
        });
      }

      _chat = model.startChat(history: history);

      if (_messages.isEmpty) {
        _messages.add({
          'role': 'model',
          'text': 'Assalam-o-Alaikum! Welcome to Farmer Assistant. '
              'Aap farming, crops, fertiliser, diseases, irrigation '
              'ya kisi bhi topic ke baare mein sawal pooch sakte hain.',
        });
      }
    } catch (e) {
      _error = 'Chatbot start nahi ho saka: $e';
    }

    if (mounted) {
      setState(() => _starting = false);
      _scrollToBottom();
    }
  }

  Future<void> _sendMessage() async {
    final question = _messageController.text.trim();

    if (question.isEmpty || _loading || _chat == null) return;

    _messageController.clear();

    setState(() {
      _messages.add({
        'role': 'user',
        'text': question,
      });
      _loading = true;
      _error = null;
    });

    _scrollToBottom();

    try {
      await _historyCollection.add({
        'role': 'user',
        'text': question,
        'createdAt': FieldValue.serverTimestamp(),
      });

      final response = await _chat.sendMessage(
        Content.text('$_systemPrompt\n\nFarmer question: $question'),
      );

      final answer = response.text?.trim();

      if (answer == null || answer.isEmpty) {
        throw Exception('AI returned an empty response.');
      }

      await _historyCollection.add({
        'role': 'model',
        'text': answer,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        _messages.add({
          'role': 'model',
          'text': answer,
        });
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = _friendlyError(e);
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        _scrollToBottom();
      }
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString();

    if (message.contains('permission-denied') ||
        message.contains('PERMISSION_DENIED')) {
      return 'Firebase permission issue. Please check Firestore rules '
          'and Firebase AI Logic setup.';
    }

    if (message.contains('API_KEY') ||
        message.contains('403') ||
        message.contains('401')) {
      return 'AI access is not authorised. Check Firebase AI Logic '
          'and App Check configuration.';
    }

    if (message.contains('429')) {
      return 'AI request limit reached. Please try again later.';
    }

    return 'Message send nahi ho saka. Internet aur Firebase setup '
        'check karein. Details: $message';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _clearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear chat history?'),
        content: const Text(
          'This will delete your saved chatbot conversation.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final docs = await _historyCollection.get();
      final batch = FirebaseFirestore.instance.batch();

      for (final doc in docs.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();

      if (!mounted) return;

      setState(() {
        _messages.clear();
        _messages.add({
          'role': 'model',
          'text': 'Your chat has been cleared. How can I help you?',
        });
        _error = null;
      });

      final model = FirebaseAI.googleAI().generativeModel(
        model: 'gemini-3.8-flash',
      );
      _chat = model.startChat();
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Could not clear history: $e');
      }
    }
  }

  Widget _suggestion(String text) {
    return ActionChip(
      label: Text(text),
      onPressed: _loading || _starting
          ? null
          : () {
              _messageController.text = text;
              _sendMessage();
            },
    );
  }

  Widget _messageBubble(Map<String, dynamic> message) {
    final isUser = message['role'] == 'user';

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF1F6B45) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            if (!isUser)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 5,
              ),
          ],
        ),
        child: SelectableText(
          message['text']?.toString() ?? '',
          style: TextStyle(
            height: 1.5,
            color: isUser ? Colors.white : const Color(0xFF26352C),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xFFE3F2E8),
              child: Icon(Icons.smart_toy, color: Color(0xFF1F6B45)),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI Farmer Assistant',
                    style: TextStyle(fontSize: 17),
                  ),
                  Text(
                    'Powered by Gemini AI',
                    style: TextStyle(fontSize: 11, color: Colors.green),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Clear chat history',
            onPressed: _starting ? null : _clearHistory,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _starting
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length + (_loading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length) {
                        return const Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text('AI is thinking...'),
                              ],
                            ),
                          ),
                        );
                      }

                      return _messageBubble(_messages[index]);
                    },
                  ),
          ),
          if (_error != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              color: Colors.red.shade50,
              child: Text(
                _error!,
                style: TextStyle(color: Colors.red.shade900),
              ),
            ),
          if (_messages.length <= 1 && !_starting)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _suggestion('Wheat ki fasal peeli kyun ho rahi hai?'),
                  _suggestion('Cotton ki irrigation kab karni chahiye?'),
                  _suggestion('Rice ki fasal ke liye kya ehtiyat karun?'),
                ],
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Ask anything about farming...',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 13,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF1F6B45),
                    child: IconButton(
                      onPressed: _loading || _starting ? null : _sendMessage,
                      icon: const Icon(Icons.send, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
