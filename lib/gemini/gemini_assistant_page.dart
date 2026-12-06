import 'package:material_ui/material_ui.dart';

import '../services/gemini_service.dart';
import '../services/gemini_repository.dart';

class GeminiAssistantPage extends StatefulWidget {
  final GeminiRepository? geminiRepository;

  const GeminiAssistantPage({
    super.key,
    this.geminiRepository,
  });

  @override
  State<GeminiAssistantPage> createState() =>
      _GeminiAssistantPageState();
}

class _GeminiAssistantPageState
    extends State<GeminiAssistantPage> {
  late final GeminiRepository _geminiService;
  final TextEditingController _questionController =
      TextEditingController();
  final ScrollController _scrollController =
      ScrollController();

  final List<Map<String, String>> _messages = [];

  bool _isLoading = false;

  final Color _primaryColor = const Color(0xFF176B67);

  @override
  void initState() {
    super.initState();
    _geminiService = widget.geminiRepository ?? GeminiService();
  }

  @override
  void dispose() {
    _questionController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendQuestion() async {
    final question = _questionController.text.trim();

    if (question.isEmpty || _isLoading) return;

    setState(() {
      _messages.add({
        'role': 'user',
        'text': question,
      });

      _isLoading = true;
      _questionController.clear();
    });

    _scrollToBottom();

    try {
      final answer =
          await _geminiService.askQuestion(question);

      if (!mounted) return;

      setState(() {
        _messages.add({
          'role': 'gemini',
          'text': answer,
        });
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _messages.add({
          'role': 'error',
          'text': 'Unable to get a response from Gemini. '
              'Please check your internet connection and try again.',
        });
      });

      debugPrint('Gemini error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        _scrollToBottom();
      }
    }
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

  void _clearConversation() {
    setState(() {
      _messages.clear();
      _questionController.clear();
    });
  }

  Widget _buildMessage(Map<String, String> message) {
    final isUser = message['role'] == 'user';
    final isError = message['role'] == 'error';

    return Align(
      alignment:
          isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUser
              ? _primaryColor
              : isError
                  ? Colors.red.shade50
                  : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isUser
                      ? Icons.person_outline
                      : isError
                          ? Icons.error_outline
                          : Icons.auto_awesome,
                  size: 17,
                  color: isUser
                      ? Colors.white
                      : isError
                          ? Colors.red
                          : _primaryColor,
                ),
                const SizedBox(width: 6),
                Text(
                  isUser ? 'You' : isError ? 'Error' : 'Gemini AI',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isUser
                        ? Colors.white
                        : isError
                            ? Colors.red
                            : _primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SelectableText(
              message['text'] ?? '',
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: isUser
                    ? Colors.white
                    : isError
                        ? Colors.red.shade900
                        : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeMessage() {
    return Expanded(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: _primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.auto_awesome,
                  size: 48,
                  color: _primaryColor,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Gemini Hotel Assistant',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF173D3A),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Hello! I am your AI hotel assistant. '
                'Ask me anything about hotel reservations, '
                'room types, check-in or hotel services.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              _buildSuggestion(
                'What room is suitable for a family of four?',
              ),
              _buildSuggestion(
                'What should I prepare before checking in?',
              ),
              _buildSuggestion(
                'What is the difference between single and double rooms?',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestion(String question) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      child: OutlinedButton(
        onPressed: _isLoading
            ? null
            : () {
                _questionController.text = question;
                _sendQuestion();
              },
        style: OutlinedButton.styleFrom(
          foregroundColor: _primaryColor,
          side: BorderSide(
            color: _primaryColor.withValues(alpha: 0.3),
          ),
          padding: const EdgeInsets.all(13),
          alignment: Alignment.centerLeft,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          question,
          style: const TextStyle(fontSize: 13),
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _questionController,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Ask Gemini a question...',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (_) => _sendQuestion(),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 48,
              height: 48,
              child: FilledButton(
                onPressed: _isLoading ? null : _sendQuestion,
                style: FilledButton.styleFrom(
                  backgroundColor: _primaryColor,
                  padding: EdgeInsets.zero,
                  shape: const CircleBorder(),
                ),
                child: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gemini Hotel Assistant',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Powered by Google Gemini',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Clear conversation',
            onPressed: _isLoading ? null : _clearConversation,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_messages.isEmpty)
            _buildWelcomeMessage()
          else
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  return _buildMessage(_messages[index]);
                },
              ),
            ),

          if (_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _primaryColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Gemini is thinking...',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

          _buildInputArea(),
        ],
      ),
    );
  }
}
