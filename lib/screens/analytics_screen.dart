import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_colors.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final List<Map<String, dynamic>> _categories = [
    {"name": "Groceries", "value": 4820},
    {"name": "Dining", "value": 3210},
    {"name": "Transport", "value": 1640},
    {"name": "Shopping", "value": 2890},
    {"name": "Bills", "value": 3950},
    {"name": "Fun", "value": 1180},
  ];

  final List<Map<String, dynamic>> _budgets = [
    {"name": "Groceries", "spent": 4820, "limit": 6000},
    {"name": "Dining", "spent": 3210, "limit": 3500},
    {"name": "Transport", "spent": 1640, "limit": 2000},
  ];

  final List<Map<String, dynamic>> _merchants = [
    {"name": "Carrefour Market", "cat": "Groceries", "amount": 1840, "visits": 12},
    {"name": "Talabat", "cat": "Dining", "amount": 1420, "visits": 18},
    {"name": "Uber", "cat": "Transport", "amount": 980, "visits": 22},
    {"name": "Amazon.eg", "cat": "Shopping", "amount": 2140, "visits": 6},
    {"name": "Vodafone", "cat": "Bills", "amount": 650, "visits": 3},
  ];

  final List<Map<String, dynamic>> _transactions = [
    {"id": "t1", "m": "Carrefour Market", "c": "Groceries", "a": -412, "t": "Today, 2:14 PM", "pts": 8},
    {"id": "t2", "m": "Salary — Acme Co.", "c": "Income", "a": 18500, "t": "Today, 9:00 AM", "pts": 25},
    {"id": "t3", "m": "Talabat", "c": "Dining", "a": -186, "t": "Yesterday, 8:42 PM", "pts": 4},
    {"id": "t4", "m": "Uber", "c": "Transport", "a": -95, "t": "Yesterday, 1:05 PM", "pts": 2},
    {"id": "t5", "m": "Vodafone Bill", "c": "Bills", "a": -650, "t": "Mon, 10:30 AM", "pts": 13},
  ];

  String _listView = 'merchants';

  final List<Map<String, dynamic>> _goals = [
    {"name": "Emergency Fund", "current": 32500, "target": 50000},
    {"name": "New Laptop", "current": 8400, "target": 22000},
  ];

  // Inline add-budget form state
  bool _showAddBudgetForm = false;
  final TextEditingController _limitCtrl = TextEditingController();
  String _selectedBudgetCategory = '';

  void _toggleAddBudgetForm() {
    setState(() {
      _showAddBudgetForm = !_showAddBudgetForm;
      if (_showAddBudgetForm) {
        _selectedBudgetCategory = _categories.first['name'] as String;
        _limitCtrl.clear();
      }
    });
  }

  void _createBudget() {
    final lim = int.tryParse(_limitCtrl.text) ?? 0;
    if (lim > 0 && _selectedBudgetCategory.isNotEmpty) {
      setState(() {
        _budgets.add({"name": _selectedBudgetCategory, "limit": lim, "spent": 0});
        _showAddBudgetForm = false;
      });
    }
  }

  void _showAddGoalSheet() {
    final nameCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('New goal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Goal name')),
              const SizedBox(height: 8),
              TextField(controller: targetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Target (EGP)')),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  final tgt = int.tryParse(targetCtrl.text) ?? 0;
                  if (name.isNotEmpty && tgt > 0) {
                    setState(() => _goals.add({'name': name, 'current': 0, 'target': tgt}));
                    Navigator.pop(ctx);
                  }
                },
                child: const Text('Create goal'),
              )
            ]),
          ),
        );
      },
    );
  }

  String _formatCurrency(num v) => v.toString();

  String _pieColor(int idx) {
    // simple palette
    const cols = [0xFF2F8C82, 0xFFD9A441, 0xFF7C9BB5, 0xFFE2604F, 0xFFB58AC0, 0xFFE8956E];
    return cols[idx % cols.length].toString();
  }

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final background = isLight ? const Color(0xFFFAFAFA) : AppColors.background;
    final primary = isLight ? const Color(0xFF168577) : AppColors.primary;
    final surface = isLight ? Colors.white : AppColors.surface;
    final textPrimary = isLight ? Colors.black : AppColors.textPrimary;
    final textSecondary = isLight ? const Color(0xFF4B4B4B) : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(title: const Text('Analytics'), backgroundColor: primary),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Where it goes', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('Overview of your spending by category', style: TextStyle(color: AppColors.textPrimary.withOpacity(0.9), fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Chart area: donut / bar - swipe horizontally to change (now ABOVE budgets)
          GestureDetector(
            onHorizontalDragEnd: (d) {
              setState(() {
                _chartView = _chartView == 'donut' ? 'bar' : 'donut';
              });
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Spend by category', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textPrimary)),
                  const SizedBox(height: 12),
                  _chartView == 'donut' ? _buildPieChart(surface, textPrimary, textSecondary) : _buildBarChart(surface, textPrimary, textSecondary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _chartViewDot('donut'),
            const SizedBox(width: 6),
            _chartViewDot('bar'),
          ]),
          Center(child: Text('Swipe to switch chart', style: TextStyle(color: textSecondary, fontSize: 11))),
          const SizedBox(height: 16),

          // Monthly budgets heading + inline "+ Add budget"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Monthly budgets', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textPrimary)),
              TextButton.icon(
                onPressed: _toggleAddBudgetForm,
                icon: Icon(_showAddBudgetForm ? Icons.close : Icons.add, size: 16, color: AppColors.primary),
                label: Text(_showAddBudgetForm ? 'Cancel' : 'Add budget', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 4),

          // Inline add-budget form (expands under the heading, no bottom sheet)
          if (_showAddBudgetForm)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedBudgetCategory.isEmpty ? _categories.first['name'] as String : _selectedBudgetCategory,
                        decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                        items: _categories.map((c) => DropdownMenuItem<String>(value: c['name'] as String, child: Text(c['name'] as String))).toList(),
                        onChanged: (v) => setState(() => _selectedBudgetCategory = v ?? _selectedBudgetCategory),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _limitCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Limit EGP', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
                        onPressed: _createBudget,
                        child: const Text('Create budget'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                        onPressed: _toggleAddBudgetForm,
                        child: const Text('Cancel'),
                      ),
                    ),
                  ]),
                ],
              ),
            ),

          Column(
            children: _budgets.map((b) {
              final pct = b['spent'] / (b['limit'] as num);
              final over = pct >= 1;
              final warn = pct >= 0.85 && !over;
              final col = over ? AppColors.danger : warn ? AppColors.primaryDark : AppColors.primary;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(b['name'], style: TextStyle(color: textPrimary, fontWeight: FontWeight.w700)),
                        Text('${b['spent']} / ${b['limit']}', style: TextStyle(color: textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(value: pct > 1 ? 1 : pct.toDouble(), color: col, backgroundColor: textSecondary.withOpacity(0.12), minHeight: 8),
                    ),
                    if (warn) Padding(padding: const EdgeInsets.only(top: 8), child: Text('85% used — almost at your limit', style: TextStyle(color: AppColors.primaryDark)))
                    else if (over) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Over limit by ${b['spent'] - b['limit']}', style: TextStyle(color: AppColors.danger)))
                  ],
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 6),
          // Merchants / Transactions toggle
          Row(children: [
            Expanded(
                child: GestureDetector(
              onTap: () => setState(() => _listView = 'merchants'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(color: _listView == 'merchants' ? AppColors.primary : surface, borderRadius: BorderRadius.circular(12)),
                child: Center(child: Text('Top merchants', style: TextStyle(color: _listView == 'merchants' ? Colors.white : textPrimary, fontWeight: FontWeight.w700))),
              ),
            )),
            const SizedBox(width: 8),
            Expanded(
                child: GestureDetector(
              onTap: () => setState(() => _listView = 'transactions'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(color: _listView == 'transactions' ? AppColors.primary : surface, borderRadius: BorderRadius.circular(12)),
                child: Center(child: Text('Recent transactions', style: TextStyle(color: _listView == 'transactions' ? Colors.white : textPrimary, fontWeight: FontWeight.w700))),
              ),
            )),
          ]),
          const SizedBox(height: 8),
          if (_listView == 'merchants')
            Container(
              decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: _merchants.map((m) => ListTile(
                      leading: CircleAvatar(backgroundColor: AppColors.surfaceLight, child: Text(m['name'][0])),
                      title: Text(m['name'], style: TextStyle(fontWeight: FontWeight.w700, color: textPrimary)),
                      subtitle: Text('${m['cat']} · ${m['visits']} visits', style: TextStyle(color: textSecondary)),
                      trailing: Text(m['amount'].toString(), style: TextStyle(fontFamily: 'monospace', color: textPrimary)),
                    )).toList(),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: _transactions.map((tx) => ListTile(
                      leading: CircleAvatar(backgroundColor: AppColors.surfaceLight, child: Text(tx['m'][0])),
                      title: Text(tx['m'], style: TextStyle(fontWeight: FontWeight.w700, color: textPrimary)),
                      subtitle: Text('${tx['c']} · ${tx['t']}', style: TextStyle(color: textSecondary)),
                      trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text((tx['a'] as num) > 0 ? '+${tx['a']}' : tx['a'].toString(), style: TextStyle(color: (tx['a'] as num) > 0 ? AppColors.primary : Colors.red)), const SizedBox(height: 4), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(99)), child: Text('+${tx['pts']} pts', style: TextStyle(color: AppColors.primary)))]),
                    )).toList(),
              ),
            ),
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () {}, child: Text('See all transactions', style: TextStyle(color: AppColors.primary)))),

          const SizedBox(height: 14),
          // Savings goals (bottom of analytics)
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Savings goals', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textPrimary)),
            TextButton(onPressed: _showAddGoalSheet, child: Text('+ New goal', style: TextStyle(color: AppColors.primary)))
          ]),
          const SizedBox(height: 8),
          Row(
            children: _goals.map((g) {
              final pct = g['current'] / (g['target'] as num);
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(12)),
                  child: Column(children: [
                    SizedBox(height: 84, child: Center(child: Text('Jar', style: TextStyle(color: AppColors.primary)))),
                    const SizedBox(height: 8),
                    Text(g['name'], style: TextStyle(fontWeight: FontWeight.w700, color: textPrimary)),
                    const SizedBox(height: 6),
                    Text('${g['current'].toString()} / ${g['target'].toString()}', style: TextStyle(color: textSecondary, fontFamily: 'monospace')),
                    const SizedBox(height: 6),
                    Text('${(pct * 100).round()}% there', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                  ]),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _chartView = 'bar';

  Widget _chartViewDot(String v) => Container(width: 8, height: 8, decoration: BoxDecoration(color: _chartView == v ? AppColors.primary : AppColors.divider, borderRadius: BorderRadius.circular(99)));

  Widget _buildPieChart(Color surface, Color textPrimary, Color textSecondary) {
    final total = _categories.fold<double>(0, (s, c) => s + (c['value'] as num).toDouble());
    return Row(children: [
      SizedBox(
        width: 160,
        height: 160,
        child: PieChart(
          PieChartData(
            sectionsSpace: 2,
            centerSpaceRadius: 40,
            sections: _categories.asMap().entries.map((e) {
              final idx = e.key;
              final c = e.value;
              final value = (c['value'] as num).toDouble();
              return PieChartSectionData(
                color: Color(int.parse(_pieColor(idx))),
                value: value,
                radius: 48,
                showTitle: false,
              );
            }).toList(),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _categories.map((c) {
            final pct = ((c['value'] as num) / total * 100).round();
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(c['name'], style: TextStyle(color: textPrimary)), Text('$pct%', style: TextStyle(color: textSecondary))]),
            );
          }).toList(),
        ),
      )
    ]);
  }

  // Horizontal bar list to match the reference design: label on the left,
  // a rounded colored bar extending right, sized proportionally to the max value.
  Widget _buildBarChart(Color surface, Color textPrimary, Color textSecondary) {
    final maxVal = _categories.fold<double>(0, (m, c) => (c['value'] as num).toDouble() > m ? (c['value'] as num).toDouble() : m);
    return Column(
      children: _categories.asMap().entries.map((e) {
        final idx = e.key;
        final c = e.value;
        final value = (c['value'] as num).toDouble();
        final fraction = maxVal == 0 ? 0.0 : (value / maxVal);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 72,
                child: Text(c['name'], style: TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w600)),
              ),
              Expanded(
                child: LayoutBuilder(builder: (ctx, constraints) {
                  final barWidth = constraints.maxWidth * fraction;
                  return SizedBox(
                    height: 22,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: barWidth.clamp(8.0, constraints.maxWidth),
                        height: 22,
                        decoration: BoxDecoration(
                          color: Color(int.parse(_pieColor(idx))),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}