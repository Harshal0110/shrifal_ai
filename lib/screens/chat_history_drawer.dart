// screens/chat_history_drawer.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../theme/app_settings_provider.dart';

class ChatHistoryDrawer extends StatelessWidget {
  final String activeSession;
  final Function(String) onSessionTap;
  final VoidCallback onNewChat;
  final bool useSmartTitles;

  const ChatHistoryDrawer({
    super.key,
    required this.activeSession,
    required this.onSessionTap,
    required this.onNewChat,
    this.useSmartTitles = true,
  });

  @override
  Widget build(BuildContext context) {
    final sessionsCollection = FirebaseFirestore.instance.collection('chat_sessions');
    final themeNotifier = Provider.of<AppSettingsProvider>(context);

    return Drawer(
      backgroundColor: Colors.grey.shade900,
      child: SafeArea(
        child: Column(
          children: [
            // ✅ New Chat button at the top
            ListTile(
              title: const Text('New Chat', style: TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.add, color: Colors.white),
              onTap: () {
                Navigator.pop(context);
                onNewChat();
              },
            ),

            const Divider(color: Colors.white24),

            // ✅ Chat Sessions List
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: sessionsCollection.orderBy('createdAt', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  if (docs.isEmpty) {
                    return const Center(
                      child: Text('No chats yet.',
                          style: TextStyle(color: Colors.white38)),
                    );
                  }

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final sessionId = doc.id;
                      final rawTitle = doc['title'] ?? '';
                      final displayTitle = useSmartTitles
                          ? (rawTitle.toString().trim().isNotEmpty ? rawTitle : 'New Chat')
                          : sessionId;

                      return ListTile(
                        title: Text(
                          displayTitle,
                          style: TextStyle(
                            color: sessionId == activeSession
                                ? Colors.lightBlueAccent
                                : Colors.white70,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
                          onPressed: () async {
                            await _deleteSession(sessionId);
                          },
                        ),
                        selected: sessionId == activeSession,
                        onTap: () {
                          Navigator.pop(context);
                          onSessionTap(sessionId);
                        },
                      );
                    },
                  );
                },
              ),
            ),

            const Divider(color: Colors.white24),

            // ✅ Theme Toggle Switch
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  const Icon(Icons.brightness_6, color: Colors.white),
                  const SizedBox(width: 10),
                  const Text('Dark Mode', style: TextStyle(color: Colors.white)),
                  const Spacer(),
                  Switch(
                    activeColor: Colors.tealAccent,
                    inactiveThumbColor: Colors.white70,
                    inactiveTrackColor: Colors.grey,
                    value: themeNotifier.themeMode == ThemeMode.dark,
                    onChanged: (value) {
                      themeNotifier.toggleTheme(value);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteSession(String sessionId) async {
    final firestore = FirebaseFirestore.instance;
    final sessionRef = firestore.collection('chat_sessions').doc(sessionId);

    // Delete messages first
    final messages = await sessionRef.collection('messages').get();
    for (final doc in messages.docs) {
      await doc.reference.delete();
    }

    // Then delete session
    await sessionRef.delete();
  }
}

