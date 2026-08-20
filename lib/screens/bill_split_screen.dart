import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import 'beneficiary_users_screen.dart';

class BillSplitScreen extends StatefulWidget {
  const BillSplitScreen({super.key});

  @override
  State<BillSplitScreen> createState() => _BillSplitScreenState();
}

class _BillSplitScreenState extends State<BillSplitScreen> {
  List<Map<String, dynamic>> items = [
    {"id": '1', "name": 'Grilled Salmon', "basePrice": 185.0, "tax": 18.5, "service": 9.25, "total": 212.75},
    {"id": '2', "name": 'Caesar Salad', "basePrice": 65.0, "tax": 6.5, "service": 3.25, "total": 74.75},
    {"id": '3', "name": 'Chicken Pasta', "basePrice": 120.0, "tax": 12.0, "service": 6.0, "total": 138.0},
  ];

  final Set<String> selected = {};
  final List<Map<String, dynamic>> persons = [];
  String nameInput = '';
  double taxPercent = 10.0;
  double svcPercent = 5.0;

  // Tip: flat EGP amount, split evenly across all currently assigned people.
  double tipAmount = 0.0;
  final TextEditingController _tipCtrl = TextEditingController();

  double get tipPerPerson => persons.isEmpty ? 0.0 : tipAmount / persons.length;

  void _applyTip() {
    setState(() {
      tipAmount = double.tryParse(_tipCtrl.text) ?? 0.0;
    });
  }

  void _recalcItem(Map<String, dynamic> it) {
    final base = (it['basePrice'] as num).toDouble();
    final tax = double.parse((base * taxPercent / 100.0).toStringAsFixed(2));
    final svc = double.parse((base * svcPercent / 100.0).toStringAsFixed(2));
    final total = double.parse((base + tax + svc).toStringAsFixed(2));
    it['tax'] = tax;
    it['service'] = svc;
    it['total'] = total;
  }

  void _recalcAllPrices() {
    for (final it in items) {
      _recalcItem(it);
    }
    for (final p in persons) {
      double t = 0.0;
      for (final it in p['items']) {
        _recalcItem(it);
        t += (it['total'] as double);
      }
      p['total'] = double.parse(t.toStringAsFixed(2));
    }
  }
  int? expandedPersonId;

  void toggleSelect(String id) {
    setState(() {
      if (selected.contains(id)) selected.remove(id);
      else selected.add(id);
    });
  }

  double get selectedTotal => selected.fold(0.0, (s, id) => s + (items.firstWhere((i) => i['id'] == id)['total'] as double));

  void showAssignDialog() {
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
              const Text('Who ordered this?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('${selected.length} item(s) · EGP ${selectedTotal.toStringAsFixed(2)}'),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLight,
                    foregroundColor: AppColors.textPrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const BeneficiaryUsersScreen()));
                  },
                  child: const Text('Banki user? Find beneficiary'),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                autofocus: true,
                decoration: const InputDecoration(hintText: 'Enter their name…'),
                onChanged: (v) => nameInput = v,
                onSubmitted: (_) => _confirmAssign(ctx),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                  onPressed: () => _confirmAssign(ctx),
                  child: const Text('Confirm'),
                ),
              )
            ]),
          ),
        );
      },
    );
  }

  void _confirmAssign(BuildContext ctx) {
    if (nameInput.trim().isEmpty || selected.isEmpty) return;
    final assigned = items.where((it) => selected.contains(it['id'])).toList();
    final total = assigned.fold(0.0, (s, it) => s + (it['total'] as double));
    setState(() {
      final existing = persons.indexWhere((p) => p['name'].toString().toLowerCase() == nameInput.trim().toLowerCase());
      if (existing >= 0) {
        persons[existing]['items'].addAll(assigned);
        persons[existing]['total'] += total;
      } else {
        persons.add({'id': DateTime.now().millisecondsSinceEpoch, 'name': nameInput.trim(), 'items': assigned, 'total': total});
      }
      items.removeWhere((it) => selected.contains(it['id']));
      selected.clear();
      nameInput = '';
    });
    Navigator.pop(ctx);
  }

  String qrForPerson(Map<String, dynamic> p) {
    if (p['name'].toString().toLowerCase() == 'me') return '';
    final data = 'instapay://pay?amount=${p['total'].toStringAsFixed(2)}&currency=EGP&to=Salma&memo=Dinner+split+from+${Uri.encodeComponent(p['name'])}';
    return 'https://api.qrserver.com/v1/create-qr-code/?size=200x200&color=0E4B47&bgcolor=E1F0EE&data=${Uri.encodeComponent(data)}';
  }

  void _showQrDialog(Map<String, dynamic> p) {
    if (p['name'].toString().toLowerCase() == 'me') return;
    final link = 'instapay://pay?amount=${p['total'].toStringAsFixed(2)}&currency=EGP&to=Salma&memo=Dinner+split+from+${Uri.encodeComponent(p['name'])}';
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Image.network(qrForPerson(p), width: 220, height: 220, fit: BoxFit.cover),
              const SizedBox(height: 8),
              Text('${p['name']} · EGP ${p['total'].toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: link));
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link copied to clipboard')));
                  },
                  child: const Text('Copy link'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.surfaceLight),
                  onPressed: () {},
                  child: const Text('Share'),
                ),
              ])
            ]),
          ),
        );
      },
    );
  }

  Future<void> _showAddItemSheet() async {
    final nameCtrl = TextEditingController();
    final baseCtrl = TextEditingController();
    final ok = await showModalBottomSheet<bool>(context: context, isScrollControlled: true, builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(padding: const EdgeInsets.all(16), child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Add item', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          TextField(controller: nameCtrl, decoration: const InputDecoration(hintText: 'Item name')),
          TextField(controller: baseCtrl, keyboardType: TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(hintText: 'Base price')),
          const SizedBox(height: 12),
          Row(children: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), const SizedBox(width: 8), ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add'))])
        ])),
      );
    });
    if (ok == true) {
      final base = double.tryParse(baseCtrl.text) ?? 0.0;
      final tax = double.parse((base * taxPercent / 100.0).toStringAsFixed(2));
      final svc = double.parse((base * svcPercent / 100.0).toStringAsFixed(2));
      final total = double.parse((base + tax + svc).toStringAsFixed(2));
      setState(() {
        items.add({'id': DateTime.now().millisecondsSinceEpoch.toString(), 'name': nameCtrl.text.isEmpty ? 'Item' : nameCtrl.text, 'basePrice': base, 'tax': tax, 'service': svc, 'total': total});
      });
    }
  }

  Future<void> _showAssignFromUnassignedSheet(Map<String, dynamic> p) async {
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No unassigned items left')));
      return;
    }
    final Set<String> pick = {};
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('Add items for ${p['name']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                ...items.map((it) {
                  final sel = pick.contains(it['id']);
                  return CheckboxListTile(
                    value: sel,
                    title: Text(it['name']),
                    subtitle: Text('EGP ${it['total'].toStringAsFixed(2)}'),
                    onChanged: (v) => setSheetState(() {
                      if (v == true) pick.add(it['id']); else pick.remove(it['id']);
                    }),
                  );
                }),
                const SizedBox(height: 12),
                Row(children: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                    onPressed: () {
                      final toMove = items.where((it) => pick.contains(it['id'])).toList();
                      final moveTotal = toMove.fold(0.0, (s, it) => s + (it['total'] as double));
                      setState(() {
                        p['items'].addAll(toMove);
                        p['total'] = (p['total'] as double) + moveTotal;
                        items.removeWhere((it) => pick.contains(it['id']));
                      });
                      Navigator.pop(ctx);
                    },
                    child: const Text('Add'),
                  ),
                ])
              ]),
            ),
          );
        });
      },
    );
  }

  Future<void> _confirmDeleteItem(Map<String, dynamic> it) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete item?'),
        content: Text('Remove "${it['name']}" from the bill? This can\'t be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      setState(() {
        items.removeWhere((x) => x['id'] == it['id']);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final background = isLight ? const Color(0xFFFAFAFA) : AppColors.background;
    final surface = isLight ? Colors.white : AppColors.surface;
    final textPrimary = isLight ? Colors.black : AppColors.textPrimary;
    final textSecondary = isLight ? const Color(0xFF4B4B4B) : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(title: const Text('Split the bill'), backgroundColor: AppColors.primary),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Settings (Edit % only, centered)
        Card(
          color: surface,
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Tax & Service %', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Tax: ${taxPercent.toStringAsFixed(2)}%', style: TextStyle(color: textSecondary, fontSize: 13)),
                Text('Service: ${svcPercent.toStringAsFixed(2)}%', style: TextStyle(color: textSecondary, fontSize: 13)),
              ]),
              const SizedBox(height: 12),
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  ),
                  onPressed: () async {
                    final taxCtrl = TextEditingController(text: taxPercent.toStringAsFixed(2));
                    final svcCtrl = TextEditingController(text: svcPercent.toStringAsFixed(2));
                    final res = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Set tax and service percentages'),
                        content: Column(mainAxisSize: MainAxisSize.min, children: [
                          TextField(controller: taxCtrl, keyboardType: TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Tax %')),
                          TextField(controller: svcCtrl, keyboardType: TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Service %')),
                        ]),
                        actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save'))],
                      ),
                    );
                    if (res == true) {
                      setState(() {
                        taxPercent = double.tryParse(taxCtrl.text) ?? taxPercent;
                        svcPercent = double.tryParse(svcCtrl.text) ?? svcPercent;
                        _recalcAllPrices();
                      });
                    }
                  },
                  child: const Text('Edit %'),
                ),
              ),
            ]),
          ),
        ),

        // Add tip card
        Card(
          color: surface,
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Add tip', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _tipCtrl,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Tip amount (EGP)', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16)),
                  onPressed: _applyTip,
                  child: const Text('Apply'),
                ),
              ]),
              if (tipAmount > 0) ...[
                const SizedBox(height: 8),
                Text(
                  persons.isEmpty
                      ? 'EGP ${tipAmount.toStringAsFixed(2)} tip — assign someone first to split it'
                      : 'EGP ${tipPerPerson.toStringAsFixed(2)} added to each of ${persons.length} ${persons.length == 1 ? 'person' : 'people'}',
                  style: TextStyle(color: textSecondary, fontSize: 12),
                ),
              ],
            ]),
          ),
        ),
        if (persons.isNotEmpty) ...[
          const Text('Assigned', style: TextStyle(letterSpacing: 1, fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Column(
            children: persons.map((p) {
              final id = p['id'] as int;
              return Card(
                color: surface,
                margin: const EdgeInsets.only(bottom: 10),
                child: ExpansionTile(
                  key: ValueKey(id),
                  title: Row(children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final nameCtrl = TextEditingController(text: p['name'].toString());
                          final keep = await showDialog<bool?>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Edit name'),
                              content: TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
                              ],
                            ),
                          );
                          if (keep == true && nameCtrl.text.trim().isNotEmpty) {
                            setState(() {
                              p['name'] = nameCtrl.text.trim();
                            });
                          }
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(p['name']?.toString() ?? '', style: TextStyle(color: textPrimary, fontWeight: FontWeight.w700, fontSize: 12)),
                            if (tipAmount > 0)
                              Text('incl. EGP ${tipPerPerson.toStringAsFixed(2)} tip', style: TextStyle(color: textSecondary, fontSize: 10)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 60, maxWidth: 110),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text('EGP ${((p['total'] as double) + tipPerPerson).toStringAsFixed(2)}', style: TextStyle(fontFamily: 'monospace', color: textPrimary)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (p['name'].toString().toLowerCase() != 'me') ...[
                      IconButton(icon: const Icon(Icons.qr_code, size: 20), onPressed: () => _showQrDialog(p)),
                      IconButton(icon: const Icon(Icons.link, size: 20), onPressed: () {
                        final link = 'instapay://pay?amount=${p['total'].toStringAsFixed(2)}&currency=EGP&to=Salma&memo=Dinner+split+from+${Uri.encodeComponent(p['name'])}';
                        Clipboard.setData(ClipboardData(text: link));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link copied to clipboard')));
                      }),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, size: 22),
                        tooltip: 'Add items for ${p['name']}',
                        onPressed: () => _showAssignFromUnassignedSheet(p),
                      ),
                    ],
                  ]),
                  children: [
                    ...List<Widget>.from((p['items'] as List).map((it) => ListTile(
                          title: Text(it['name'], style: TextStyle(color: textPrimary)),
                          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                            Text(it['total'].toStringAsFixed(2), style: TextStyle(fontFamily: 'monospace', color: textPrimary)),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.edit, size: 18),
                              onPressed: () async {
                                final nameCtrl = TextEditingController(text: it['name'].toString());
                                final baseCtrl = TextEditingController(text: (it['basePrice'] as double).toStringAsFixed(2));
                                final keep = await showDialog<bool?>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Edit item'),
                                    content: Column(mainAxisSize: MainAxisSize.min, children: [
                                      TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
                                      TextField(controller: baseCtrl, keyboardType: TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Base price')),
                                    ]),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
                                    ],
                                  ),
                                );
                                if (keep == true) {
                                  setState(() {
                                    final oldTotal = it['total'] as double;
                                    it['name'] = nameCtrl.text;
                                    it['basePrice'] = double.tryParse(baseCtrl.text) ?? (it['basePrice'] as double);
                                    _recalcItem(it);
                                    final diff = (it['total'] as double) - oldTotal;
                                    p['total'] = (p['total'] as double) + diff;
                                  });
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.undo, size: 18),
                              onPressed: () {
                                setState(() {
                                  items.add(Map<String, dynamic>.from(it));
                                  p['items'].removeWhere((x) => x['id'] == it['id']);
                                  p['total'] = (p['total'] as double) - (it['total'] as double);
                                  // if person has no items left, remove them
                                  if ((p['items'] as List).isEmpty) {
                                    persons.removeWhere((pp) => pp['id'] == p['id']);
                                  }
                                });
                              },
                            ),
                          ]),
                        ))),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
        ],

        if (items.isNotEmpty) ...[
          Text('Unassigned · ${items.length} item(s)', style: TextStyle(letterSpacing: 1, fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card(
            color: surface,
            child: Column(
              children: items.map((it) {
                final sel = selected.contains(it['id']);
                return InkWell(
                  onTap: () => toggleSelect(it['id']),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.divider))),
                    child: Row(children: [
                      Container(width: 22, height: 22, decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: sel ? AppColors.primary : AppColors.divider), color: sel ? AppColors.primary : Colors.transparent), child: sel ? const Icon(Icons.check, size: 16, color: Colors.white) : null),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(it['name'], style: TextStyle(color: textPrimary, fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text('Base ${it['basePrice'].toStringAsFixed(2)} · tax ${it['tax'].toStringAsFixed(2)} · svc ${it['service'].toStringAsFixed(2)}', style: TextStyle(color: textSecondary, fontSize: 12))])),
                      // amount + edit
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(it['total'].toStringAsFixed(2), style: TextStyle(fontFamily: 'monospace', color: sel ? AppColors.primary : textPrimary)),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.edit, size: 18),
                          onPressed: () async {
                            final nameCtrl = TextEditingController(text: it['name'].toString());
                            final baseCtrl = TextEditingController(text: (it['basePrice'] as double).toStringAsFixed(2));
                            final keep = await showDialog<bool?>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Edit item'),
                                content: Column(mainAxisSize: MainAxisSize.min, children: [
                                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
                                  TextField(controller: baseCtrl, keyboardType: TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Base price')),
                                ]),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                  TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
                                ],
                              ),
                            );
                            if (keep == true) {
                              setState(() {
                                it['name'] = nameCtrl.text;
                                it['basePrice'] = double.tryParse(baseCtrl.text) ?? (it['basePrice'] as double);
                                _recalcItem(it);
                              });
                            }
                          },
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                          tooltip: 'Delete item',
                          onPressed: () => _confirmDeleteItem(it),
                        )
                      ])
                    ]),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.surfaceLight,
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
              onPressed: _showAddItemSheet,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add item'),
            ),
          ),
        ] else ...[
          Center(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.surfaceLight,
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
              onPressed: _showAddItemSheet,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add item'),
            ),
          ),
        ],

        if (items.isEmpty && persons.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            color: surface,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                const Icon(Icons.check_circle_outline, size: 40, color: Colors.green),
                const SizedBox(height: 8),
                Text('All items assigned!', style: TextStyle(color: textPrimary, fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 6),
                Text('Everyone knows what they owe. Use the + on a name above if you forgot an item.', style: TextStyle(color: textSecondary)),
              ]),
            ),
          ),
        ],
      ]),
      bottomNavigationBar: selected.isNotEmpty
          ? Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.all(14)),
                onPressed: showAssignDialog,
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Expanded(child: Text('Assign ${selected.length} item(s) → EGP ${selectedTotal.toStringAsFixed(2)}', textAlign: TextAlign.center)),
                ]),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}