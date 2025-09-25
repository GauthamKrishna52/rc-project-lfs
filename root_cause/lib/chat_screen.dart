import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'gemini_service.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage({required this.text, required this.isUser});
}

class ChatbotScreen extends StatefulWidget {
  final String selectedLanguage;
  const ChatbotScreen({Key? key, required this.selectedLanguage}) : super(key: key);

  @override
  _ChatbotScreenState createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  final GeminiService _geminiService = GeminiService();
  late String _selectedLanguage;

  late stt.SpeechToText _speech;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = widget.selectedLanguage;
    _messages.add(ChatMessage(text: _getTranslatedString('greeting'), isUser: false));
    _speech = stt.SpeechToText();
  }

  void _handleSubmitted(String text) async {
    if (text.trim().isEmpty) return;

    _textController.clear();
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final response = await _geminiService.generateText(text);
      _handleBotResponse(response.text);
    } catch (e) {
      _handleBotResponse("Sorry, I'm having trouble connecting. Please try again.");
    }
  }

  void _handleBotResponse(String text) {
     if (mounted) {
        setState(() {
          _messages.add(ChatMessage(text: text, isUser: false));
          _isLoading = false;
        });
        _scrollToBottom();
     }
  }

  // --- UPDATED VOICE INPUT LOGIC FOR REGIONAL LANGUAGES ---
  void _handleVoiceInput() async {
    if (_isListening) {
      _speech.stop();
    } else {
      bool available = await _speech.initialize(
        onStatus: (status) {
          if (status == stt.SpeechToText.notListeningStatus || status == stt.SpeechToText.doneStatus) {
            if (mounted) {
              setState(() => _isListening = false);
            }
          }
        },
        onError: (errorNotification) {
          print('Speech error: $errorNotification');
          if (mounted) {
            setState(() => _isListening = false);
          }
        },
      );

      if (available) {
        setState(() => _isListening = true);
        
        // --- CORRECTION ---
        // We now pass the correct language locale to the speech recognizer.
        String localeId = _languageToLocaleId[_selectedLanguage] ?? 'en_US';
        print('Listening in locale: $localeId'); // For debugging

        _speech.listen(
          localeId: localeId, // This tells the recognizer which language to expect.
          pauseFor: const Duration(seconds: 10),
          onResult: (result) {
            setState(() {
              _textController.text = result.recognizedWords;
            });
          },
        );
      } else {
        print("The user has denied the use of speech recognition.");
        setState(() => _isListening = false);
      }
    }
  }
  
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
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
        title: Text(_getTranslatedString('appbar_title')),
        backgroundColor: Colors.green[700],
        actions: [_buildLanguageSelector()],
      ),
      body: Column(
        children: [
          Flexible(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(8.0),
              itemCount: _messages.length,
              itemBuilder: (_, int index) => _buildMessageRow(_messages[index]),
            ),
          ),
          if (_isLoading) _buildTypingIndicator(),
          const Divider(height: 1.0),
          Container(
            decoration: BoxDecoration(color: Theme.of(context).cardColor),
            child: _buildTextComposer(),
          ),
        ],
      ),
    );
  }

  Widget _buildTextComposer() {
    return IconTheme(
      data: IconThemeData(color: Theme.of(context).primaryColor),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
        child: Row(
          children: [
            Flexible(
              child: TextField(
                controller: _textController,
                onSubmitted: _handleSubmitted,
                decoration: InputDecoration.collapsed(
                  hintText: _isListening ? "Listening..." : _getTranslatedString('input_hint'),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 4.0),
              child: IconButton(
                icon: const Icon(Icons.send),
                onPressed: () {
                  if (_isListening) {
                    _speech.stop();
                  }
                  _handleSubmitted(_textController.text);
                },
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 4.0),
              child: IconButton(
                icon: Icon(_isListening ? Icons.mic : Icons.mic_none),
                color: _isListening ? Colors.red : Theme.of(context).primaryColor,
                tooltip: _getTranslatedString('voice_tooltip'),
                onPressed: _handleVoiceInput,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageRow(ChatMessage message) {
    final alignment = message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start;
    final bubbleColor = message.isUser ? Colors.green[100] : Colors.grey[200];
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        mainAxisAlignment: alignment,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.circular(15.0),
              ),
              child: Text(message.text, style: const TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 10),
          Text(_getTranslatedString('bot_thinking'), style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildLanguageSelector() {
    return PopupMenuButton<String>(
      onSelected: (String result) {
        setState(() {
          _selectedLanguage = result;
          _messages.clear();
          _messages.add(ChatMessage(text: _getTranslatedString('greeting'), isUser: false));
        });
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(value: 'en', child: Text('English')),
        const PopupMenuItem<String>(value: 'hi', child: Text('हिंदी')),
        const PopupMenuItem<String>(value: 'ml', child: Text('മലയാളം')),
        const PopupMenuItem<String>(value: 'ta', child: Text('தமிழ்')),
      ],
      icon: const Icon(Icons.language),
    );
  }

  // Maps our simple language codes to the specific locale IDs required by the speech_to_text package.
  static const Map<String, String> _languageToLocaleId = {
    'en': 'en_US', // English (United States)
    'hi': 'hi_IN', // Hindi (India)
    'ml': 'ml_IN', // Malayalam (India)
    'ta': 'ta_IN', // Tamil (India)
  };

  static const Map<String, Map<String, String>> _localizedStrings = {
    'en': {
      'greeting': 'How can I help you with your farm today?',
      'input_hint': 'Ask me anything about farming...',
      'voice_tooltip': 'Ask with voice',
      'appbar_title': 'Crop Helper Chatbot',
      'bot_thinking': 'AI is thinking...'
    },
    'hi': {
      'greeting': 'मैं आज आपकी कैसे मदद कर सकता हूँ?',
      'input_hint': 'खेती के बारे में कुछ भी पूछें...',
      'voice_tooltip': 'आवाज़ से पूछें',
      'appbar_title': 'फसल सहायक चैटबॉट',
      'bot_thinking': 'एआई सोच रहा है...'
    },
    'ml': {
      'greeting': 'ഇന്ന് ഞാൻ നിങ്ങളെ എങ്ങനെ സഹായിക്കണം?',
      'input_hint': 'കൃഷിയെക്കുറിച്ച് എന്തും ചോയിക്കൂ...',
      'voice_tooltip': 'ശബ്ദം ഉപയോഗിച്ച് ചോദിക്കുക',
      'appbar_title': 'വിള സഹായി ചാറ്റ്ബോട്ട്',
      'bot_thinking': 'AI ചിന്തിക്കുന്നു...'
    },
    'ta': {
      'greeting': 'ഇന്ന് ഞാൻ നിങ്ങൾക്ക് എങ്ങനെ உதவ முடியும்?',
      'input_hint': ' விவசாயம் பற்றி எதுவும் கேளுங்கள்...',
      'voice_tooltip': 'குரல் மூலம் கேளுங்கள்',
      'appbar_title': 'பயிர் உதவியாளர் சாட்போட்',
      'bot_thinking': 'AI யோசிக்கிறது...'
    },
  };

  String _getTranslatedString(String key) {
    return _localizedStrings[_selectedLanguage]?[key] ?? _localizedStrings['en']![key]!;
  }
}

