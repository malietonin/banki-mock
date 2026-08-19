import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/account.dart';

class PayCardScreen extends StatefulWidget {
  const PayCardScreen({super.key});

  @override
  State<PayCardScreen> createState() => _PayCardScreenState();
}

enum _AmountOption { minimum, lastStatement, total, other }

class _PayCardScreenState extends State<PayCardScreen> {
  AccountModel? _selectedAccount;
  _AmountOption _selectedAmount = _AmountOption.other;
  final _otherAmountController = TextEditingController();

  static const String _cardNumber = '4219XXXXXXXX9858';

  @override
  void dispose() {
    _otherAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pay My Card'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              backgroundColor: Colors.white,
              radius: 16,
              child: Text('£',
                  style: TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _FieldLabel('To Card *'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              children: [
                const Icon(Icons.credit_card, color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    _cardNumber,
                    style: TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.w600),
                  ),
                ),
                // No "Select" button here — it was redundant and non-functional (P3/S3).
                // The card was already chosen before reaching this screen.
              ],
            ),
          ),
          const SizedBox(height: 20),

          const _FieldLabel('From Account *'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.divider),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<AccountModel>(
                isExpanded: true,
                value: _selectedAccount,
                hint: Row(
                  children: const [
                    Icon(Icons.account_balance_wallet_outlined,
                        color: AppColors.textSecondary, size: 20),
                    SizedBox(width: 10),
                    Text('Select account',
                        style: TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
                dropdownColor: AppColors.surface,
                icon: const Icon(Icons.keyboard_arrow_down,
                    color: AppColors.primary),
                items: mockAccounts.map((acc) {
                  return DropdownMenuItem(
                    value: acc,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Icon(acc.icon, color: AppColors.primary, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(acc.label,
                                    style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 13)),
                                Text('${acc.number}  |  ${acc.balance}',
                                    style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 11)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedAccount = value),
              ),
            ),
          ),
          const SizedBox(height: 28),

          const _FieldLabel('Transfer Amount'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              children: [
                _amountOption(
                  option: _AmountOption.minimum,
                  title: 'Minimum Amount',
                  value: 'EGP 0.00',
                ),
                _divider(),
                _amountOption(
                  option: _AmountOption.lastStatement,
                  title: 'Last Statement Amount',
                  value: 'EGP 0.00',
                ),
                _divider(),
                _amountOption(
                  option: _AmountOption.total,
                  title: 'Total Amount',
                  value: 'EGP -254,182.22',
                ),
                _divider(),
                _amountOption(
                  option: _AmountOption.other,
                  title: 'Other Amount',
                  value: null,
                ),
                if (_selectedAmount == _AmountOption.other)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(48, 0, 16, 14),
                    child: TextField(
                      controller: _otherAmountController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        prefixText: 'EGP ',
                        prefixStyle: TextStyle(color: AppColors.textSecondary),
                        hintText: '0.00',
                        hintStyle: TextStyle(color: AppColors.textSecondary),
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          ElevatedButton(
            onPressed: () {},
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Text('Pay', style: TextStyle(fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, color: AppColors.divider);

  Widget _amountOption({
    required _AmountOption option,
    required String title,
    String? value,
  }) {
    final selected = _selectedAmount == option;
    return RadioListTile<_AmountOption>(
      value: option,
      groupValue: _selectedAmount,
      onChanged: (v) => setState(() => _selectedAmount = v!),
      activeColor: AppColors.primary,
      dense: true,
      title: Text(
        title,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14, // same size as the rest of the page — fixes P5
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      subtitle: value != null
          ? Text(value,
              style: const TextStyle(color: AppColors.primary, fontSize: 12))
          : null,
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        fontSize: 15,
      ),
    );
  }
}