import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class BeneficiaryUsersScreen extends StatelessWidget {
  const BeneficiaryUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beneficiary users'), backgroundColor: AppColors.primary),
      body: const Center(child: Text('Beneficiary users screen (placeholder)')),
    );
  }
}
