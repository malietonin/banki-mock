import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/account.dart';
import '../widgets/account_card.dart';
import 'menu_screen.dart';
import 'pay_card_screen.dart';

class HomeScreen extends StatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;

  const HomeScreen({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _hideBalance = false;

  void _openMenu() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MenuScreen(
          themeMode: widget.themeMode,
          onThemeChanged: widget.onThemeChanged,
        ),
      ),
    );
  }

  void _onNavTap(int index) {
    if (index == 0) {
      _openMenu();
    } else if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PayCardScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final primary = isLight ? const Color(0xFF168577) : AppColors.primary;
    final textPrimary = isLight ? Colors.black : AppColors.textPrimary;
    final textSecondary = isLight ? const Color(0xFF4B4B4B) : AppColors.textSecondary;
    final surface = isLight ? Colors.white : AppColors.surface;
    final surfaceLight = isLight ? const Color(0xFFF2F4F4) : AppColors.surfaceLight;
    final background = isLight ? const Color(0xFFFAFAFA) : AppColors.background;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.menu, color: Colors.white),
          onPressed: _openMenu,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              backgroundColor: Colors.white,
              radius: 16,
              child: Text(
                '£',
                style: TextStyle(
                  color: primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: surfaceLight,
                child: Icon(Icons.person_outline, color: primary),
              ),
              const SizedBox(width: 10),
              Text(
                'Hello, Hannah',
                style: TextStyle(
                  color: textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(Icons.refresh, color: primary),
                onPressed: () {},
              ),
              IconButton(
                icon: Icon(
                  _hideBalance ? Icons.visibility_off : Icons.visibility,
                  color: primary,
                ),
                onPressed: () => setState(() => _hideBalance = !_hideBalance),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isLight ? 0.05 : 0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('You Have',
                    style: TextStyle(color: textSecondary, fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  _hideBalance ? 'EGP ••••••' : 'EGP 1,345,279.00',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.emoji_events_outlined, color: primary, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      _hideBalance ? '••••' : '81,015',
                      style: TextStyle(
                        color: textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.add_circle_outline, color: primary, size: 18),
                      label: Text('Apply for Products',
                          style: TextStyle(color: primary)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Special offers for you',
              style: TextStyle(
                  color: primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 15)),
          const SizedBox(height: 10),
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: surfaceLight,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isLight ? 0.04 : 0.16),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Enjoy a special interest rate on personal loans starting from 22% with 0% admin fees',
                    style: TextStyle(color: textPrimary, fontSize: 12),
                  ),
                ),
                Icon(Icons.credit_card, color: primary, size: 32),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Accounts',
              style: TextStyle(
                  color: primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 15)),
          const SizedBox(height: 10),
          ...mockAccounts.map(
            (acc) => AccountCard(
              account: acc,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PayCardScreen()),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: textSecondary,
        currentIndex: 1,
        onTap: _onNavTap,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Menu'),
          BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet), label: 'Accounts'),
          BottomNavigationBarItem(icon: Icon(Icons.send), label: 'Transfers'),
          BottomNavigationBarItem(icon: Icon(Icons.credit_card), label: 'Cards'),
        ],
      ),
    );
  }
}