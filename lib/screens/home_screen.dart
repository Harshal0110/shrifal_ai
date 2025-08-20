// Refactored version of ShrifalHomeScreen with all implemented changes

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'chat_screen.dart';
import '../screens/shrifal_screens/hub_tab.dart';
import '../screens/shrifal_screens/discover_tab.dart';
import '../screens/shrifal_screens/profile_tab.dart';
import '../screens/chat_history_drawer.dart';
import '../widgets/bottom_nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:shrifal_ai/theme/app_settings_provider.dart';
import 'shrifal_screens/stock_analyst.dart';

class ShrifalHomeScreen extends StatefulWidget {
  final String initialSession;
  const ShrifalHomeScreen({super.key, required this.initialSession});

  @override
  State<ShrifalHomeScreen> createState() => _ShrifalHomeScreenState();
}

class _ShrifalHomeScreenState extends State<ShrifalHomeScreen> {
  late String _currentSessionId;
  int _currentIndex = 2;
  bool _triggerVoice = false;
  bool _isListening = false;
  final GlobalKey<ShrifalChatScreenState> _chatKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _currentSessionId = widget.initialSession;
  }

  Future<void> _createNewSession() async {
    final firestore = FirebaseFirestore.instance;
    final sessions = await firestore.collection('chat_sessions').get();

    for (final doc in sessions.docs) {
      final msgs = await doc.reference.collection('messages').get();
      if (msgs.docs.isEmpty) {
        await doc.reference.delete();
      }
    }

    final newSession = await firestore.collection('chat_sessions').add({
      'title': 'New Chat',
      'titleGenerated': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    setState(() => _currentSessionId = newSession.id);
  }

  Future<void> _deleteSession(String sessionId) async {
    final firestore = FirebaseFirestore.instance;
    final sessionRef = firestore.collection('chat_sessions').doc(sessionId);
    final messages = await sessionRef.collection('messages').get();
    for (final msg in messages.docs) {
      await msg.reference.delete();
    }
    await sessionRef.delete();

    if (_currentSessionId == sessionId) {
      await _createNewSession();
    }
  }

  void _navigateToSession(String sessionId) {
    setState(() {
      _currentSessionId = sessionId;
    });
  }

  Widget _getScreenForIndex(int index) {
    switch (index) {
      case 0:
        return const HubScreen();
      case 1: return const StockAnalystScreen();
      case 2:
        return Consumer<AppSettingsProvider>(
          builder: (context, settings, _) {
            return ShrifalChatScreen(
              key: _chatKey,
              sessionId: _currentSessionId,
              triggerVoiceMode: _triggerVoice,
              onListeningChanged: (val) => setState(() => _isListening = val),
              chatLanguage: settings.chatLanguage, // 🔥 inject here
            );
          },
        );

      case 3:
        return const DiscoverScreen();
      case 4:
        return const ProfileScreen();
      default:
        return const Center(child: Text('Unknown'));
    }
  }


  bool get _isChatScreen => _currentIndex == 2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _isChatScreen
          ? ChatHistoryDrawer(
        activeSession: _currentSessionId,
        onSessionTap: _navigateToSession,
        onNewChat: _createNewSession,
        useSmartTitles: true,
      )
          : null,
      body: Builder(
        builder: (context) => Stack(
          children: [
            _getScreenForIndex(_currentIndex),
            if (_isChatScreen)
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12, top: 4),
                  child: IconButton(
                    icon: const Icon(Icons.menu, size: 28, color: Colors.teal),
                    onPressed: () {
                      Scaffold.of(context).openDrawer();
                    },
                  ),
                ),
              ),
            if (_isListening)
              Positioned(
                bottom: 100,
                left: MediaQuery.of(context).size.width / 2 - 120,
                child: Container(
                  width: 240,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade100.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.hearing, size: 18, color: Colors.teal),
                      SizedBox(width: 8),
                      Text(
                        "Listening… Tap logo to cancel",
                        style: TextStyle(color: Colors.teal),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: ShrifalBottomNavBar(
        currentIndex: _currentIndex,
        onTabSelected: (index) => setState(() => _currentIndex = index),
        onCenterButtonPressed: () {
          if (_isListening) {
            _chatKey.currentState?.stopListening();
          } else {
            setState(() => _currentIndex = 2);
          }
        },
        onCenterButtonLongPressed: () {
          setState(() {
            _triggerVoice = true;
            _currentIndex = 2;
          });
          Future.delayed(const Duration(milliseconds: 300), () {
            if (_triggerVoice) {
              setState(() => _triggerVoice = false);
            }
          });
        },
        isListening: _isListening,
      ),
    );
  }
}

