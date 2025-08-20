// widgets/bottom_nav_bar.dart

import 'package:flutter/material.dart';

class ShrifalBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabSelected;
  final VoidCallback onCenterButtonPressed;
  final VoidCallback onCenterButtonLongPressed;
  final bool isListening;

  const ShrifalBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    required this.onCenterButtonPressed,
    required this.onCenterButtonLongPressed,
    required this.isListening,
  });

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: Colors.white,
      elevation: 8,
      child: SizedBox(
        height: 72,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 🔹 Main row with navigation icons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildIcon(Icons.dashboard, 0),
                _buildIcon(Icons.bubble_chart, 1),
                const SizedBox(width: 56), // gap for center logo
                _buildIcon(Icons.explore, 3),
                _buildIcon(Icons.person, 4),
              ],
            ),

            // 🔘 Center Shrifal logo button
            GestureDetector(
              onTap: onCenterButtonPressed,
              onLongPress: onCenterButtonLongPressed,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                width: isListening ? 72 : 64,
                height: isListening ? 72 : 64,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: isListening
                      ? [
                    BoxShadow(
                      color: Colors.teal.withOpacity(0.6),
                      blurRadius: 16,
                      spreadRadius: 3,
                    )
                  ]
                      : [],
                ),
                child: Image.asset(
                  'assets/images/shrifal_avatar.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(IconData icon, int index) {
    final isActive = index == currentIndex;
    return IconButton(
      icon: Icon(
        icon,
        color: isActive ? Colors.teal : Colors.grey,
      ),
      onPressed: () => onTabSelected(index),
    );
  }
}

