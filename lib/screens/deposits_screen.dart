import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'certificates_screen.dart';

class DepositsScreen extends StatelessWidget {
  const DepositsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final primary = isLight ? const Color(0xFF168577) : AppColors.primary;
    final background = isLight ? const Color(0xFFFAFAFA) : AppColors.background;
    final surface = isLight ? Colors.white : AppColors.surface;
    final textPrimary = isLight ? Colors.black : AppColors.textPrimary;
    final divider = isLight ? const Color(0xFFE7E7E7) : AppColors.divider;

    final entries = [
      'Create Certificate of Deposit',
      'Create Time Deposit',
      'View Certificate of Deposits',
      'View Time Deposits',
    ];

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Deposits'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView.separated(
          itemCount: entries.length,
          separatorBuilder: (context, index) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final title = entries[index];
            final shouldOpenCertificates = title.startsWith('Create ');

            return GestureDetector(
              onTap: shouldOpenCertificates
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CertificatesScreen(),
                        ),
                      );
                    }
                  : null,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 72,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(14),
                          bottomLeft: Radius.circular(14),
                          topRight: Radius.circular(8),
                          bottomRight: Radius.circular(8),
                        ),
                        border: Border.all(color: divider),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isLight ? 0.05 : 0.18),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.account_balance_outlined, color: primary, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(
                                color: textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          Container(
                            width: 22,
                            height: 22,
                            alignment: Alignment.center,
                            margin: const EdgeInsets.only(left: 12),
                            decoration: BoxDecoration(
                              color: primary.withValues(alpha: isLight ? 0.12 : 0.22),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.chevron_right,
                              color: primary,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
