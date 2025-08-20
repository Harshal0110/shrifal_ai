// screens/shrifal_screens/discover_tab.dart

import 'package:flutter/material.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  final List<Map<String, String>> topWidgets = const [
    {'title': 'Weather', 'emoji': '⛅', 'desc': 'Pune, 29°C'},
    {'title': 'Stocks', 'emoji': '📈', 'desc': 'NIFTY50 +0.45%'},
    {'title': 'Air Quality', 'emoji': '🌫️', 'desc': 'AQI: 72 (Moderate)'},
    {'title': 'Crypto', 'emoji': '🪙', 'desc': r'BTC $61.2K'},
  ];

  final List<Map<String, String>> articles = const [
    {
      'title': 'Why AI Will Change Jobs Forever',
      'source': 'TechCrunch',
    },
    {
      'title': 'Best Diets for the Indian Lifestyle',
      'source': 'HealthifyMe',
    },
    {
      'title': 'Vastu Tips for Small Apartments',
      'source': 'Architectural Digest',
    },
    {
      'title': 'Upcoming Government Exams 2025',
      'source': 'Spardha Daily',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Discover"),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔼 Horizontal Top Cards
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: topWidgets.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final card = topWidgets[index];
                return Container(
                  width: 160,
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(card['emoji']!, style: const TextStyle(fontSize: 24)),
                      const SizedBox(height: 6),
                      Text(card['title']!, style: theme.textTheme.labelLarge),
                      const SizedBox(height: 4),
                      Text(card['desc']!, style: theme.textTheme.bodySmall),
                    ],
                  ),
                );
              },
            ),
          ),

          // 🔽 Article Feed
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: articles.length,
              itemBuilder: (context, index) {
                final article = articles[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                  child: ListTile(
                    contentPadding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    title: Text(article['title'] ?? '',
                        style: theme.textTheme.titleMedium),
                    subtitle: Text(article['source'] ?? '',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      // Later: Open article webview
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text("Open article: ${article['title']}")));
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
