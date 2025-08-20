// screens/chat_screen.dart

// ==================== IMPORTS ====================
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../widgets/prompt_suggestion.dart';
import 'package:shrifal_ai/services/prompt_service.dart';
import 'package:shrifal_ai/services/openai_service.dart';

// ==================== STATEFUL WIDGET ====================
class ShrifalChatScreen extends StatefulWidget {
  final String sessionId;
  final bool triggerVoiceMode; // new flag
  final ValueChanged<bool>? onListeningChanged;
  final bool autoSpeak;
  final String? systemPrompt;
  final String? autoFillPrompt;
  final String chatLanguage; // new!



  const ShrifalChatScreen({
    Key? key,
    required this.sessionId,
    this.triggerVoiceMode = false,
    this.onListeningChanged,
    this.autoSpeak = false,
    this.systemPrompt,
    this.autoFillPrompt,
    required this.chatLanguage,
  }) : super(key: key);

  @override
  State<ShrifalChatScreen> createState() => ShrifalChatScreenState();
}

// ==================== STATE CLASS ====================

class ShrifalChatScreenState extends State<ShrifalChatScreen> with TickerProviderStateMixin {

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late FlutterTts _flutterTts;
  late stt.SpeechToText _speech;
  late AnimationController _micAnimationController;
  late Animation<double> _micScaleAnimation;
  bool _autoSpeak = false;
  bool _showPromptSuggestions = true;
  int _expandedCategoryIndex = -1;

  bool _isListening = false;
  bool _isStreaming = false;
  int? _speakingIndex;
  GlobalKey<ShrifalChatScreenState>? _chatKey;

  // ==================== INIT ====================
  @override
  void initState() {
    super.initState();
    _checkIfNewSession(widget.sessionId);
    if (widget.autoFillPrompt != null) {
      _controller.text = widget.autoFillPrompt!;
      // Optional: You could trigger _sendMessage(widget.autoFillPrompt) directly here
    }
    // ==================== INIT HELPERS ====================

    _flutterTts = FlutterTts()
      ..setLanguage("mr-IN")
      ..setSpeechRate(0.45)
      ..setCompletionHandler(() => setState(() => _speakingIndex = null))
      ..setCancelHandler(() => setState(() => _speakingIndex = null));



    _speech = stt.SpeechToText();
    _micAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )
      ..repeat(reverse: true);

    _micScaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: _micAnimationController,
        curve: Curves.easeInOut,
      ),
    );
  }


  // ==================== CORE CHAT FUNCTIONS ====================

  Future<void> stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
    widget.onListeningChanged?.call(false);
  }

  // ==================== DISPOSE ====================
  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _flutterTts.stop();
    _speech.stop();
    _micAnimationController.dispose();
    super.dispose();
  }

  Future<void> _checkIfNewSession(String sessionId) async {
    final messages = await FirebaseFirestore.instance
        .collection('chat_sessions')
        .doc(sessionId)
        .collection('messages')
        .get();

    setState(() {
      _showPromptSuggestions = messages.docs.isEmpty;
    });
  }

// ==================== WIDGET UPDATE HANDLER ====================
  @override
  void didUpdateWidget(covariant ShrifalChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Voice mode trigger check
    if (widget.triggerVoiceMode && !oldWidget.triggerVoiceMode) {
      _autoSpeak = widget.autoSpeak;
      _listen();
    }

    // New session detected
    if (widget.sessionId != oldWidget.sessionId) {
      _checkIfNewSession(widget.sessionId);
    }
  }


  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0); // for reverse:true
      }
    });
  }


  Future<void> _generateSmartTitle(String sessionId) async {
    final sessionRef = FirebaseFirestore.instance
        .collection('chat_sessions')
        .doc(sessionId);
    final messagesRef = sessionRef.collection('messages');

    final chatSnapshot = await messagesRef.orderBy('timestamp').limit(6).get();
    final history = chatSnapshot.docs.map((doc) =>
    {
      'role': doc['role'],
      'content': doc['text'] ?? '',
    }).toList();

    final systemPrompt = {
      "role": "system",
      "content":
      "You are a helpful AI that generates concise, clear and topic-specific titles for chat sessions. Title must be under 6 words, and no punctuation or emojis. Respond with only the title text.",
    };

    final messages = [systemPrompt, ...history];
    final rawTitle = await OpenAIService.createChatCompletion(messages);

    final finalTitle = rawTitle
        .trim()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .split(' ')
        .map((word) =>
    word.isNotEmpty
        ? word[0].toUpperCase() + word.substring(1).toLowerCase()
        : '')
        .join(' ');

    if (finalTitle.isNotEmpty) {
      await sessionRef.update({'title': finalTitle, 'titleGenerated': true});
    }
  }

  Future<void> _sendMessage([String? inputText]) async {
    final text = (inputText ?? _controller.text).trim();
    if (text.isEmpty || _isStreaming) return;

    setState(() {
      _isStreaming = true;
      _showPromptSuggestions = false;
    });

    _controller.clear();
    setState(() => _isStreaming = true);

    final sessionRef = FirebaseFirestore.instance
        .collection('chat_sessions')
        .doc(widget.sessionId);
    final messagesRef = sessionRef.collection('messages');

    await messagesRef.add({
      'role': 'user',
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });

    final placeholder = await messagesRef.add({
      'role': 'assistant',
      'text': '',
      'timestamp': FieldValue.serverTimestamp(),
    });

    final chatSnapshot = await messagesRef.orderBy('timestamp').get();
    final chatHistory = chatSnapshot.docs.map<Map<String, Object?>>((doc) {
      return {
        'role': doc['role'],
        'content': doc['text'] ?? '',
      };
    }).toList();
    // ✅ Inject custom system prompt if available
    final chatLang = widget.chatLanguage; // Chat language comes from Provider via widget.chatLanguage (reactive)





    String content;
    switch (chatLang) {
      case "English":
        content =
        "You are Shrifal, a witty, street-smart assistant from Maharashtra. "
            "You speak in clear, simple English but keep a playful, warm tone. "
            "Add light humor and friendly reactions before giving helpful answers.";
        break;
      case "Marathi":
        content =
        "तू श्रीफल नावाचा एक हुशार, मजेशीर आणि स्थानिक दोस्त आहेस. "
            "तू फक्त बोलक्या, सहज आणि थोडंफार विनोदी मराठीत उत्तरं देतोस. "
            "मदत करण्यापूर्वी नेहमी एखादी मजेशीर किंवा आपुलकीची प्रतिक्रिया दे.";
        break;
      case "Mix":
      default:
        content =
        "तू श्रीफल नावाचा एक हुशार, मजेशीर आणि स्थानिक दोस्त आहेस. "
            "तुझी भाषा मराठी किंवा मराठी-इंग्रजी मिक्स असू शकते, अगदी जशी लोक प्रत्यक्ष बोलतात. "
            "थोडंफार विनोद, हलकीफुलकी टिंगल आणि आपुलकी जप.";
    }


    final systemPrompt = {
      'role': 'system',
      'content': PromptService.getSystemPrompt(
        chatLanguage: widget.chatLanguage,
      ),
    };




    final fullMessages = <Map<String, Object?>>[
      systemPrompt,
      ...chatHistory,
    ];


    String fullResponse = '';
    try {
      await for (final token in OpenAIService.streamGPTResponseWithHistory(fullMessages)){
        fullResponse += token;
        await placeholder.update({'text': fullResponse});
        setState(() {});
        _scrollToBottom();
      }
    } catch (e) {
      await placeholder.update({'text': '⚠️ Error: $e'});
    } finally {
      setState(() => _isStreaming = false);

      final sessionSnapshot = await sessionRef.get();
      final data = sessionSnapshot.data();
      final isTitleGenerated = data?['titleGenerated'] ?? false;

      if (!isTitleGenerated) {
        final messagesSnapshot = await messagesRef.get();
        final userMessages = messagesSnapshot.docs.where((doc) => doc['role'] == 'user').toList();

        if (userMessages.length >= 3) {
          await _generateSmartTitle(widget.sessionId);
        }
      }

    }
  }

  void _listen() async {
    if (!await _speech.initialize()) return;
    setState(() => _isListening = true);
    widget.onListeningChanged?.call(true);

    _speech.listen(
      localeId: 'mr-IN',
      partialResults: true,
      onResult: (val) async {
        final spoken = val.recognizedWords.trim();
        _controller.text = spoken;

        if (val.finalResult && spoken.isNotEmpty) {
          setState(() => _isListening = false);
          widget.onListeningChanged?.call(false);
          await _speech.stop();
          await _sendMessage(spoken);
        }
      },
    );
  }
  void toggleListening() async {
    if (_isListening) {
      await _speech.stop();
      _micAnimationController.stop();
      setState(() => _isListening = false);
      widget.onListeningChanged?.call(false);
    } else {
      _micAnimationController.repeat(reverse: true);
      _listen();
    }
  }


  void _speak(String text, int index) async {
    if (_speakingIndex == index) {
      await _flutterTts.stop();
      setState(() => _speakingIndex = null);
    } else {
      await _flutterTts.stop();
      setState(() => _speakingIndex = index);
      await _flutterTts.speak(text.replaceAll("**", ""));
    }
  }


  // ==================== UI ====================
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final messagesRef = FirebaseFirestore.instance
        .collection('chat_sessions')
        .doc(widget.sessionId)
        .collection('messages')
        .orderBy('timestamp');

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.colorScheme.background,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_nature, color: Colors.greenAccent),
            const SizedBox(width: 8),
            Text('Shrifal AI', style: theme.textTheme.titleMedium),
          ],
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/chat_bg.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
          ),

          // Main Chat
          Column(
            children: [
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: messagesRef.snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final docs = snapshot.data!.docs;
                    return ListView.builder(
                      controller: _scrollController,
                      reverse: true,
                      padding: const EdgeInsets.all(12),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final doc = docs[docs.length - 1 - index];
                        final isUser = doc['role'] == 'user';
                        final text = doc['text'] ?? '';
                        return Align(
                          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                          child: Column(
                            crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isUser
                                      ? theme.colorScheme.primary.withOpacity(0.2)
                                      : theme.cardColor.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: isUser
                                    ? Text(text, style: theme.textTheme.bodyMedium)
                                    : MarkdownBody(data: text),
                              ),
                              if (!isUser && text.isNotEmpty)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: () => _speak(text, index),
                                      icon: Icon(
                                        _speakingIndex == index ? Icons.stop : Icons.volume_up,
                                        color: theme.iconTheme.color,
                                        size: 18,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        Clipboard.setData(ClipboardData(text: text));
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Copied to clipboard')),
                                        );
                                      },
                                      icon: Icon(Icons.copy, size: 18, color: theme.iconTheme.color),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              if (_showPromptSuggestions)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.white.withOpacity(0.2)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "🤖 How can I help you?",
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                alignment: WrapAlignment.center,
                                children: List.generate(promptSections.length, (index) {
                                  final section = promptSections[index];
                                  final isSelected = _expandedCategoryIndex == index;
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    child: Column(
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _expandedCategoryIndex = isSelected ? -1 : index;
                                            });
                                          },
                                          child: AnimatedContainer(
                                            duration: const Duration(milliseconds: 250),
                                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.teal.shade200.withOpacity(0.5),
                                                  Colors.teal.shade400.withOpacity(0.6),
                                                ],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              ),
                                              borderRadius: BorderRadius.circular(30),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black12,
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 3),
                                                )
                                              ],
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  section['title'],
                                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                                                ),
                                                const SizedBox(width: 6),
                                                AnimatedRotation(
                                                  duration: const Duration(milliseconds: 250),
                                                  turns: isSelected ? 0.5 : 0.0,
                                                  child: const Icon(Icons.shuffle, size: 16, color: Colors.white),
                                                )
                                              ],
                                            ),
                                          ),
                                        ),
                                        if (isSelected)
                                          Column(
                                            children: [
                                              const SizedBox(height: 10),
                                              Wrap(
                                                spacing: 8,
                                                runSpacing: 8,
                                                children: (section['prompts'] as List<String>).map((prompt) {
                                                  return GestureDetector(
                                                    onTap: () {
                                                      setState(() {
                                                        _controller.text = prompt;
                                                        _showPromptSuggestions = false;
                                                        _expandedCategoryIndex = -1;
                                                      });
                                                    },
                                                    child: Chip(
                                                      label: Text(prompt, style: const TextStyle(fontSize: 12)),
                                                      backgroundColor: Colors.white.withOpacity(0.9),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(20),
                                                        side: BorderSide(color: Colors.teal.shade200),
                                                      ),
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              /* Positioned(
                bottom: 90,
                left: 12,
                right: 12,
                child: AnimatedOpacity(
                  opacity: 1.0,
                  duration: const Duration(milliseconds: 300),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      _buildFloatingPromptChip("माझं राशीभविष्य काय आहे?"),
                      _buildFloatingPromptChip("आजचं पंचांग काय आहे?"),
                      _buildFloatingPromptChip("माझं लग्न कधी होईल?"),
                    ],
                  ),
                ),
              ), */
              // Input Bar
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: theme.cardColor.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: theme.dividerColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        style: theme.textTheme.bodyMedium,
                        maxLines: null,
                        decoration: InputDecoration.collapsed(
                          hintText: 'Type something... 🤖',
                          hintStyle: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.send, color: Colors.teal),
                      onPressed: () => _sendMessage(),
                    ),
                  ],
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
/*Widget _buildFloatingPromptChip(String prompt) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _controller.text = prompt;
          _showPromptSuggestions = false;
        });
      },
      child: Chip(
        label: Text(prompt, style: const TextStyle(fontSize: 12)),
        backgroundColor: Colors.white.withOpacity(0.8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.teal.shade100),
        ),
        elevation: 4,
      ),
    );
  }
*/
}

