import 'package:flutter/material.dart';

class AccountModel {
  final String number;
  final String label;
  final String balance;
  final IconData icon;

  const AccountModel({
    required this.number,
    required this.label,
    required this.balance,
    required this.icon,
  });
}

// Mock data standing in for what would normally come from your API
const List<AccountModel> mockAccounts = [
  AccountModel(
    number: '15018180113846',
    label: 'Saving Account - Quarterly Interest',
    balance: 'EGP 131,081.03',
    icon: Icons.savings_outlined,
  ),
  AccountModel(
    number: '00021800098728',
    label: 'Saving Account - Yearly Interest',
    balance: 'EGP 134.38',
    icon: Icons.savings_outlined,
  ),
  AccountModel(
    number: '00021090036832',
    label: 'Current A/C - Staff',
    balance: 'EGP 1,122.94',
    icon: Icons.account_balance_wallet_outlined,
  ),
  AccountModel(
    number: '11188180005394',
    label: 'Current A/C - Staff Profit Share',
    balance: 'EGP 0.17',
    icon: Icons.account_balance_wallet_outlined,
  ),
];