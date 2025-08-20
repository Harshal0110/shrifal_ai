// lib/screens/shrifal_screens/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shrifal_ai/generated/app_localizations.dart';
import 'package:shrifal_ai/theme/app_settings_provider.dart';
import 'package:provider/provider.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String selectedAppLangLabel = "English";
  String selectedChatLangLabel = "Mix";

  @override
  void initState() {
    super.initState();
    _loadLangPrefs();
  }

  Future<void> _loadLangPrefs() async {
    selectedAppLangLabel = await UserPreferences.getAppLanguage();
    selectedChatLangLabel = await UserPreferences.getChatLanguage();
    setState(() {});
  }

  void _showLanguagePicker(
      BuildContext context, {
        required String title,
        required List<String> options,
        required String selectedValue,
        required Function(String) onSelected,
      }) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          ...options.map((lang) => RadioListTile<String>(
            title: Text(lang),
            value: lang,
            groupValue: selectedValue,
            onChanged: (val) {
              if (val != null) {
                onSelected(val);
                Navigator.pop(ctx);
              }
            },
          )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.profileTitle),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 👤 Profile Header
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundImage: AssetImage('assets/images/shrifal_avatar.png'),
                ),
                const SizedBox(height: 12),
                Text("Shrifal User",
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text("user@example.com", style: theme.textTheme.bodySmall),
                TextButton(onPressed: () {}, child: Text(loc.editProfile)),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ⚙️ App Settings
          _sectionTitle(loc.appSettings),
          _buildTile(Icons.notifications, loc.notifications, "On"),
          _buildTile(Icons.dark_mode, loc.darkMode, "Enabled"),
          _buildTile(Icons.color_lens, loc.theme, "Default"),

          const SizedBox(height: 24),

          // 🌐 Language
          _sectionTitle(loc.languageAndInput),
          _buildTile(
            Icons.language,
            loc.appLanguage,
            selectedAppLangLabel,
            onTap: () => _showLanguagePicker(
              context,
              title: loc.appLanguage,
              options: ["English", "Marathi"],
              selectedValue: selectedAppLangLabel,
              onSelected: (val) async {
                await UserPreferences.setAppLanguage(val);
                Provider.of<AppSettingsProvider>(context, listen: false).setLocale(
                    val == "English" ? "en" : "mr"
                );
                setState(() => selectedAppLangLabel = val);
              },
            ),
          ),
          _buildTile(
            Icons.translate,
            loc.chatLanguage,
            selectedChatLangLabel,
            onTap: () => _showLanguagePicker(
              context,
              title: loc.chatLanguage,
              options: ["English", "Marathi", "Mix"],
              selectedValue: selectedChatLangLabel,
              onSelected: (val) async {
                Provider.of<AppSettingsProvider>(context, listen: false).setChatLanguage(val);
                setState(() => selectedChatLangLabel = val);

              },
            ),
          ),
          _buildTile(Icons.record_voice_over, loc.voiceOutput, "Enabled"),
          _buildTile(Icons.keyboard_alt, loc.defaultInput, "Voice"),

          const SizedBox(height: 24),

          // 🧠 Custom Prompts
          _sectionTitle(loc.customPrompts),
          _buildTile(Icons.lightbulb, loc.savedPrompts, "3 saved"),
          _buildTile(Icons.add_circle_outline, loc.addNewPrompt, ""),

          const SizedBox(height: 24),

          // 📁 Saved Content
          _sectionTitle(loc.myContent),
          _buildTile(Icons.bookmark, loc.bookmarkedAnswers, "12 saved"),
          _buildTile(Icons.description, loc.savedResumes, "4 items"),

          const SizedBox(height: 24),

          // 🔐 Privacy
          _sectionTitle(loc.privacyAndSecurity),
          _buildTile(Icons.lock, loc.manageSessions, ""),
          _buildTile(Icons.privacy_tip, loc.privacyPolicy, ""),
          _buildTile(Icons.delete_forever, loc.deleteAccount, "Danger", isDestructive: true),

          const SizedBox(height: 24),

          // 📢 About
          _sectionTitle(loc.aboutAndFeedback),
          _buildTile(Icons.feedback, loc.sendFeedback, ""),
          _buildTile(Icons.share, loc.shareApp, ""),
          _buildTile(Icons.info, loc.version, "v1.0.0"),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
    );
  }

  Widget _buildTile(
      IconData icon,
      String title,
      String subtitle, {
        bool isDestructive = false,
        VoidCallback? onTap,
      }) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : Colors.teal),
      title: Text(title),
      subtitle: subtitle.isNotEmpty
          ? Text(subtitle, style: TextStyle(color: isDestructive ? Colors.red : null))
          : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class UserPreferences {
  static Future<void> setAppLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("app_lang", lang);
  }

  static Future<String> getAppLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("app_lang") ?? "English";
  }

  static Future<void> setChatLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("chat_lang", lang);
  }

  static Future<String> getChatLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("chat_lang") ?? "Mix";
  }
}
