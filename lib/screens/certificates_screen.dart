import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// --- Mock models -----------------------------------------------------

class CertificateProduct {
  final String name;
  final String type; // 'Fixed' or 'Floating'
  final double annualRate; // %
  final int termMonths;
  final double minAmount;

  CertificateProduct({
    required this.name,
    required this.type,
    required this.annualRate,
    required this.termMonths,
    required this.minAmount,
  });
}

class BankAccount {
  final String label;
  final String number;
  final double balance;

  BankAccount({
    required this.label,
    required this.number,
    required this.balance,
  });
}

final List<CertificateProduct> mockCertificates = [
  CertificateProduct(
    name: 'Diamond Fixed EGP 3 Years CD - Monthly Interest',
    type: 'Fixed',
    annualRate: 17,
    termMonths: 36,
    minAmount: 10000,
  ),
  CertificateProduct(
    name: 'Pearl Floating EGP 3 years CD - Monthly Interest',
    type: 'Floating',
    annualRate: 19,
    termMonths: 36,
    minAmount: 10000,
  ),
  CertificateProduct(
    name: 'Prestige Fixed EGP 3 Years CD - Monthly Interest',
    type: 'Fixed',
    annualRate: 18,
    termMonths: 36,
    minAmount: 400000,
  ),
];

final List<BankAccount> mockAccounts = [
  BankAccount(label: 'Current Account', number: '**** 4521', balance: 1345279),
  BankAccount(label: 'Savings Account', number: '**** 7788', balance: 82015),
];

/// --- Screen ------------------------------------------------------------

class CertificatesScreen extends StatefulWidget {
  const CertificatesScreen({super.key});

  @override
  State<CertificatesScreen> createState() => _CertificatesScreenState();
}

class _CertificatesScreenState extends State<CertificatesScreen> {
  final _amountController = TextEditingController();

  CertificateProduct? _selectedCertificate;
  bool _certificateListOpen = false;

  BankAccount? _selectedDebitAccount;
  BankAccount? _selectedCreditAccount;

  bool _autoRenewal = false;
  bool _transferInterestSame = true; // true = "Yes" (matches new default)

  double _calculatedTotal = 0;
  double _calculatedRate = 0;

  double get _amount => double.tryParse(_amountController.text) ?? 0;

  bool get _canCalculate => _selectedCertificate != null && _amount > 0;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _selectCertificate(CertificateProduct c) {
    setState(() {
      _selectedCertificate = c;
      _certificateListOpen = false;
      // Reset a stale calculation when the product changes.
      _calculatedTotal = 0;
      _calculatedRate = 0;
    });
  }

  void _onCalculate() {
    if (!_canCalculate) return;
    final term = _selectedCertificate!.termMonths;
    final rate = _selectedCertificate!.annualRate;
    final interest = _amount * (rate / 100) * (term / 12);
    setState(() {
      _calculatedTotal = _amount + interest;
      _calculatedRate = rate;
    });
  }

  void _onContinue() {
    if (_selectedCertificate == null) {
      _showError('Please select a certificate');
      return;
    }
    if (_selectedDebitAccount == null) {
      _showError('Please select a debit account');
      return;
    }
    if (_amount <= 0) {
      _showError('Please enter an amount');
      return;
    }
    if (_amount < _selectedCertificate!.minAmount) {
      _showError(
        'Minimum amount for this certificate is EGP ${_selectedCertificate!.minAmount.toStringAsFixed(0)}',
      );
      return;
    }
    if (_amount > _selectedDebitAccount!.balance) {
      _showError('Selected account balance is insufficient');
      return;
    }
    if (!_transferInterestSame && _selectedCreditAccount == null) {
      _showError('Please select a credit account');
      return;
    }
    if (_calculatedTotal == 0) {
      _showError('Please calculate the earned amount first');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CertificateConfirmationScreen(
          certificate: _selectedCertificate!,
          debitAccount: _selectedDebitAccount!,
          creditAccount: _transferInterestSame ? _selectedDebitAccount! : _selectedCreditAccount!,
          amount: _amount,
          totalExpectedAmount: _calculatedTotal,
          autoRenewal: _autoRenewal,
          transferInterestSame: _transferInterestSame,
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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
    final divider = isLight ? const Color(0xFFE7E7E7) : AppColors.divider;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text('Certificates'),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.maybePop(context),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              backgroundColor: Colors.white,
              radius: 16,
              child: Text(
                'ع',
                style: TextStyle(color: primary, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Select Certificate ------------------------------------
          _card(
            surface: surface,
            isLight: isLight,
            child: _labeledField(
              label: 'Select Certificate',
              textPrimary: textPrimary,
              child: Column(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => setState(() => _certificateListOpen = !_certificateListOpen),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: divider),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _selectedCertificate?.name ?? 'Select Certificate',
                              style: TextStyle(
                                color: _selectedCertificate == null ? textSecondary : textPrimary,
                                fontWeight: _selectedCertificate == null
                                    ? FontWeight.normal
                                    : FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            _certificateListOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                            color: textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_certificateListOpen) ...[
                    const SizedBox(height: 8),
                    ...mockCertificates.map(
                      (c) => _certificateTile(
                        c,
                        selected: c == _selectedCertificate,
                        primary: primary,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                        surfaceLight: surfaceLight,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // --- Select Debit Account -----------------------------------
          _card(
            surface: surface,
            isLight: isLight,
            child: _labeledField(
              label: 'Select Debit Account',
              textPrimary: textPrimary,
              child: DropdownButtonFormField<BankAccount>(
                initialValue: _selectedDebitAccount,
                isExpanded: true,
                decoration: _dropdownDecoration(divider),
                hint: Text('Select Account', style: TextStyle(color: textSecondary)),
                items: mockAccounts
                    .map(
                      (a) => DropdownMenuItem(
                        value: a,
                        child: Text(
                          '${a.label} ${a.number}',
                          style: TextStyle(color: textPrimary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _selectedDebitAccount = value),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // --- Calculate Earned Amount ---------------------------------
          _card(
            surface: surface,
            isLight: isLight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Calculate Earned Amount',
                  style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold, fontSize: 17),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: _amountBox(
                        label: 'Enter Amount',
                        editable: true,
                        controller: _amountController,
                        displayValue: null,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                        surfaceLight: surfaceLight,
                        divider: divider,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: primary.withValues(alpha: isLight ? 0.1 : 0.2),
                        ),
                        child: Icon(Icons.compare_arrows, color: primary, size: 18),
                      ),
                    ),
                    Expanded(
                      child: _amountBox(
                        label: 'Total Amount',
                        editable: false,
                        controller: null,
                        displayValue: _calculatedTotal.toStringAsFixed(2),
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                        surfaceLight: surfaceLight,
                        divider: divider,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _canCalculate ? _onCalculate : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _canCalculate ? primary : surfaceLight,
                      foregroundColor: _canCalculate ? Colors.white : textSecondary,
                      disabledBackgroundColor: surfaceLight,
                      disabledForegroundColor: textSecondary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Calculate'),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.info_outline, color: primary, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      'Interest Rate: ${_calculatedRate == _calculatedRate.roundToDouble() ? _calculatedRate.toStringAsFixed(0) : _calculatedRate.toStringAsFixed(1)}%',
                      style: TextStyle(color: primary, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // --- Renewal Options ------------------------------------------
          _card(
            surface: surface,
            isLight: isLight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Renewal Options',
                  style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold, fontSize: 17),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Auto Renewal',
                        style: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Switch(
                      value: _autoRenewal,
                      activeThumbColor: primary,
                      activeTrackColor: primary.withValues(alpha: 0.3),
                      onChanged: (value) => setState(() => _autoRenewal = value),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: isLight ? 0.08 : 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _autoRenewal
                        ? 'Your certificate will automatically renew for the same term at maturity.'
                        : 'Your certificate amount will be redeemed to the account you used for issuance.',
                    style: TextStyle(color: textPrimary, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // --- Transfer Interest + Continue ------------------------------
          _card(
            surface: surface,
            isLight: isLight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Transfer Interest to the same deducting Account',
                  style: TextStyle(color: textPrimary, fontWeight: FontWeight.w600, fontSize: 15),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<bool>(
                        contentPadding: EdgeInsets.zero,
                        title: Text('Yes', style: TextStyle(color: textPrimary)),
                        value: true,
                        groupValue: _transferInterestSame,
                        activeColor: primary,
                        onChanged: (value) => setState(() => _transferInterestSame = value!),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<bool>(
                        contentPadding: EdgeInsets.zero,
                        title: Text('No', style: TextStyle(color: textPrimary)),
                        value: false,
                        groupValue: _transferInterestSame,
                        activeColor: primary,
                        onChanged: (value) => setState(() => _transferInterestSame = value!),
                      ),
                    ),
                  ],
                ),
                if (!_transferInterestSame) ...[
                  const SizedBox(height: 8),
                  _labeledField(
                    label: 'Select Credit Account',
                    textPrimary: textPrimary,
                    child: DropdownButtonFormField<BankAccount>(
                      initialValue: _selectedCreditAccount,
                      isExpanded: true,
                      decoration: _dropdownDecoration(divider),
                      hint: Text('Select Credit Account', style: TextStyle(color: textSecondary)),
                      items: mockAccounts
                          .map(
                            (a) => DropdownMenuItem(
                              value: a,
                              child: Text(
                                '${a.label} ${a.number}',
                                style: TextStyle(color: textPrimary),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _selectedCreditAccount = value),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _onContinue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Continue', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: textSecondary,
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        onTap: (_) {},
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'Menu'),
          BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet), label: 'Accounts'),
          BottomNavigationBarItem(icon: Icon(Icons.send), label: 'Transfers'),
          BottomNavigationBarItem(icon: Icon(Icons.credit_card), label: 'Cards'),
        ],
      ),
    );
  }

  Widget _certificateTile(
    CertificateProduct c, {
    required bool selected,
    required Color primary,
    required Color textPrimary,
    required Color textSecondary,
    required Color surfaceLight,
  }) {
    return InkWell(
      onTap: () => _selectCertificate(c),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? surfaceLight : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(Icons.event_note_outlined, color: primary, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.name,
                    style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Type: ${c.type}  •  Minimum: EGP ${_formatAmount(c.minAmount)}  •  Interest: ${c.annualRate.toStringAsFixed(2)}%',
                    style: TextStyle(color: textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _amountBox({
    required String label,
    required bool editable,
    required TextEditingController? controller,
    required String? displayValue,
    required Color textPrimary,
    required Color textSecondary,
    required Color surfaceLight,
    required Color divider,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: textSecondary, fontSize: 12)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: surfaceLight,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: divider),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            children: [
              const Text('🇪🇬', style: TextStyle(fontSize: 14)),
              Icon(Icons.keyboard_arrow_down, size: 14, color: textSecondary),
              const SizedBox(width: 4),
              Text('EGP', style: TextStyle(color: textPrimary, fontWeight: FontWeight.w600, fontSize: 12)),
              const SizedBox(width: 6),
              Expanded(
                child: editable
                    ? TextField(
                        controller: controller,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: TextStyle(color: textPrimary, fontSize: 13),
                        decoration: const InputDecoration(
                          hintText: '0.00',
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        onChanged: onChanged,
                      )
                    : Text(
                        displayValue ?? '0.00',
                        style: TextStyle(color: textPrimary, fontSize: 13),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatAmount(double value) {
    final s = value.toStringAsFixed(0);
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i != 0 && (s.length - i) % 3 == 0) buffer.write(',');
      buffer.write(s[i]);
    }
    return buffer.toString();
  }

  Widget _card({required Widget child, required Color surface, required bool isLight}) {
    return Container(
      width: double.infinity,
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
      child: child,
    );
  }

  Widget _labeledField({required String label, required Widget child, required Color textPrimary}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold, fontSize: 15),
            children: const [
              TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }

  InputDecoration _dropdownDecoration(Color divider) {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: divider),
      ),
    );
  }
}

/// --- Placeholder confirmation screen -----------------------------------

class CertificateConfirmationScreen extends StatelessWidget {
  final CertificateProduct certificate;
  final BankAccount debitAccount;
  final BankAccount creditAccount;
  final double amount;
  final double totalExpectedAmount;
  final bool autoRenewal;
  final bool transferInterestSame;

  const CertificateConfirmationScreen({
    super.key,
    required this.certificate,
    required this.debitAccount,
    required this.creditAccount,
    required this.amount,
    required this.totalExpectedAmount,
    required this.autoRenewal,
    required this.transferInterestSame,
  });

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final primary = isLight ? const Color(0xFF168577) : AppColors.primary;
    final background = isLight ? const Color(0xFFFAFAFA) : AppColors.background;
    final surface = isLight ? Colors.white : AppColors.surface;
    final textPrimary = isLight ? Colors.black : AppColors.textPrimary;
    final textSecondary = isLight ? const Color(0xFF4B4B4B) : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(title: const Text('Review')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle_outline, color: primary, size: 40),
                const SizedBox(height: 12),
                Text('Certificate Summary',
                    style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 16),
                _row('Certificate', certificate.name, textPrimary, textSecondary),
                _row('Amount', 'EGP ${amount.toStringAsFixed(0)}', textPrimary, textSecondary),
                _row('Debit Account', '${debitAccount.label} ${debitAccount.number}', textPrimary, textSecondary),
                _row('Credit Account', '${creditAccount.label} ${creditAccount.number}', textPrimary, textSecondary),
                _row('Term', '${certificate.termMonths} months', textPrimary, textSecondary),
                _row('Interest Rate', '${certificate.annualRate}%', textPrimary, textSecondary),
                _row('Total Expected Amount', 'EGP ${totalExpectedAmount.toStringAsFixed(0)}', textPrimary, textSecondary),
                _row('Auto Renewal', autoRenewal ? 'Yes' : 'No', textPrimary, textSecondary),
                _row('Transfer Interest to same account', transferInterestSame ? 'Yes' : 'No', textPrimary, textSecondary),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, Color textPrimary, Color textSecondary) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: TextStyle(color: textSecondary, fontSize: 13)),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}