import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'deposits_screen.dart';
import 'pay_card_screen.dart';
import 'analytics_screen.dart';
import 'bill_split_screen.dart';

class MenuScreen extends StatelessWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;

  const MenuScreen({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isLightMode = themeMode == ThemeMode.light;
    final primary = isLightMode ? const Color(0xFF168577) : AppColors.primary;
    final background = isLightMode ? const Color(0xFFFAFAFA) : AppColors.background;
    final surface = isLightMode ? Colors.white : AppColors.surface;
    final textPrimary = isLightMode ? Colors.black : AppColors.textPrimary;
    final textSecondary = isLightMode ? const Color(0xFF4B4B4B) : AppColors.textSecondary;
    final divider = isLightMode ? const Color(0xFFE7E7E7) : AppColors.divider;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Menu'),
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
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _simpleTile(context, Icons.home_outlined, 'Home',
              primary: primary,
              primaryText: textPrimary,
              secondaryText: textSecondary,
              onTap: () => Navigator.popUntil(context, (r) => r.isFirst)),
          ListTile(
            leading: Icon(Icons.settings_outlined, color: primary),
            title: Text('Settings',
                style: TextStyle(
                  color: textPrimary,
                  fontWeight: FontWeight.w600,
                )),
            trailing: Switch(
              value: isLightMode,
              activeThumbColor: primary,
              activeTrackColor: primary.withValues(alpha: 0.3),
              onChanged: (value) {
                onThemeChanged(value ? ThemeMode.light : ThemeMode.dark);
              },
            ),
          ),
          Divider(height: 24, color: divider),

          _categoryTile(
            context,
            icon: Icons.receipt_long_outlined,
            title: 'Bill Payments',
            subtitle: 'Pay bills, manage payments, view history',
            primary: primary,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            surface: surface,
            divider: divider,
            children: const [],
            isExpandable: false,
          ),
          _categoryTile(
            context,
            icon: Icons.pie_chart_outline,
            title: 'Analytics',
            subtitle: 'Spending breakdown, budgets, savings goals',
            primary: primary,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            surface: surface,
            divider: divider,
            children: const [],
            isExpandable: false,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AnalyticsScreen()));
            },
          ),
          _categoryTile(
            context,
            icon: Icons.call_split,
            title: 'Split the bill',
            subtitle: 'Divide a bill between friends',
            primary: primary,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            surface: surface,
            divider: divider,
            children: const [],
            isExpandable: false,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const BillSplitScreen()));
            },
          ),

          _categoryTile(
            context,
            icon: Icons.account_balance_wallet_outlined,
            title: 'Accounts & Balances',
            subtitle: 'Accounts, net worth, balances, statements, deposits',
            primary: primary,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            surface: surface,
            divider: divider,
            children: const [
              'Accounts',
              'Net Worth',
              'Balances',
              'Statements',
              'Deposits',
            ],
            onChildTap: (label) {
              if (label == 'Deposits') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DepositsScreen()),
                );
              }
            },
          ),
          _categoryTile(
            context,
            icon: Icons.send_outlined,
            title: 'Transfers',
            subtitle: 'Transfers, beneficiaries',
            primary: primary,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            surface: surface,
            divider: divider,
            children: const ['Transfers', 'Beneficiaries'],
          ),
          _categoryTile(
            context,
            icon: Icons.credit_card_outlined,
            title: 'Cards',
            subtitle: 'Manage cards, Apple Pay, Taقsit',
            primary: primary,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            surface: surface,
            divider: divider,
            children: const ['Manage cards', 'Apple Pay', 'Taقsit'],
            onChildTap: (label) {
              if (label == 'Manage cards') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PayCardScreen()),
                );
              }
            },
          ),
          _categoryTile(
            context,
            icon: Icons.local_offer_outlined,
            title: 'Products & Offers',
            subtitle: 'Apply for products, Happy Points',
            primary: primary,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            surface: surface,
            divider: divider,
            children: const ['Apply for products', 'Happy Points'],
          ),
          _categoryTile(
            context,
            icon: Icons.shield_outlined,
            title: 'Profile & Security',
            subtitle: 'Personal data, KYC update, biometrics, Banki Token',
            primary: primary,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            surface: surface,
            divider: divider,
            children: const [
              'Personal data',
              'KYC update',
              'Biometrics',
              'Banki Token',
            ],
          ),

          Divider(height: 24, color: divider),
          _simpleTile(context, Icons.more_horiz, 'More',
              primary: primary,
              primaryText: textPrimary,
              secondaryText: textSecondary),
          _simpleTile(context, Icons.headset_mic_outlined, 'Reach Us',
              primary: primary,
              primaryText: textPrimary,
              secondaryText: textSecondary),
          _simpleTile(context, Icons.logout, 'Logout',
              isDanger: true,
              primary: primary,
              primaryText: textPrimary,
              secondaryText: textSecondary),
        ],
      ),
    );
  }

  Widget _simpleTile(
    BuildContext context,
    IconData icon,
    String title, {
    bool isDanger = false,
    Color? primary,
    required Color primaryText,
    required Color secondaryText,
    VoidCallback? onTap,
  }) {
    final color = isDanger ? AppColors.danger : primaryText;
    final iconColor = isDanger ? AppColors.danger : primary ?? AppColors.primary;
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
      trailing: Icon(Icons.chevron_right, color: secondaryText),
      onTap: onTap ?? () {},
    );
  }

  Widget _categoryTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required List<String> children,
    required Color primary,
    required Color textPrimary,
    required Color textSecondary,
    required Color surface,
    required Color divider,
    bool isExpandable = true,
    void Function(String label)? onChildTap,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: primary.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: isExpandable
            ? ExpansionTile(
                leading: Icon(icon, color: primary),
                title: Text(title,
                    style: TextStyle(
                        color: textPrimary, fontWeight: FontWeight.w600)),
                subtitle: Text(subtitle,
                    style: TextStyle(color: textSecondary, fontSize: 11)),
                iconColor: primary,
                collapsedIconColor: primary,
                children: children
                    .map((label) => ListTile(
                          title: Text(label, style: TextStyle(color: textPrimary)),
                          trailing: Icon(Icons.chevron_right,
                              color: textSecondary, size: 18),
                          onTap: () => onChildTap?.call(label),
                        ))
                    .toList(),
              )
            : ListTile(
                leading: Icon(icon, color: primary),
                title: Text(title,
                    style: TextStyle(
                        color: textPrimary, fontWeight: FontWeight.w600)),
                subtitle: Text(subtitle,
                    style: TextStyle(color: textSecondary, fontSize: 11)),
                trailing: Icon(Icons.chevron_right, color: textSecondary),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                onTap: onTap ?? () {},
              ),
      ),
    );
  }
}