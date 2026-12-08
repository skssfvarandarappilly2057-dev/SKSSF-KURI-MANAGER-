import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KuriApp());
}

const months = [
  'നവംബർ', 'ഡിസംബർ', 'ജനുവരി', 'ഫെബ്രുവരി',
  'മാർച്ച്', 'ഏപ്രിൽ', 'മെയ്', 'ജൂൺ',
  'ജൂലൈ', 'ഓഗസ്റ്റ്', 'സെപ്റ്റംബർ'
];

class Kuri {
  String name;
  int amount;
  int target;
  int payout;
  int balance;
  List<String> members;
  List<String> winners;
  List<String> history;

  Kuri({
    required this.name,
    required this.amount,
    required this.target,
    required this.payout,
    this.balance = 0,
    List<String>? members,
    List<String>? winners,
    List<String>? history,
  })  : members = members ?? [],
        winners = winners ?? [],
        history = history ?? [];

  Map<String, dynamic> toJson() => {
    'name': name,
    'amount': amount,
    'target': target,
    'payout': payout,
    'balance': balance,
    'members': members,
    'winners': winners,
    'history': history,
  };

  factory Kuri.fromJson(Map<String, dynamic> j) {
    final amount = (j['amount'] as num).toInt();

    return Kuri(
      name: j['name'] ?? 'കുറി',
      amount: amount,
      target: (j['target'] as num?)?.toInt() ?? 0,
      payout: (j['payout'] as num?)?.toInt() ??
          (amount == 2000 ? 21000 :
           amount == 3000 ? 32000 : 50000),
      balance: (j['balance'] as num?)?.toInt() ?? 0,
      members: List<String>.from(j['members'] ?? []),
      winners: List<String>.from(j['winners'] ?? []),
      history: List<String>.from(j['history'] ?? []),
    );
  }
}

class KuriApp extends StatefulWidget {
  const KuriApp({super.key});

  @override
  State<KuriApp> createState() => _KuriAppState();
}

class _KuriAppState extends State<KuriApp> {
  List<Kuri> kuris = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString('skssf_kuris');

      if (data != null) {
        final list = jsonDecode(data) as List;
        kuris = list.map((e) => Kuri.fromJson(e)).toList();
      } else {
        kuris = [
          Kuri(
            name: '2000 രൂപ കുറി',
            amount: 2000,
            target: 27,
            payout: 21000,
            balance: 72000,
          ),
          Kuri(
            name: '3000 രൂപ കുറി',
            amount: 3000,
            target: 34,
            payout: 32000,
          ),
          Kuri(
            name: '5000 രൂപ കുറി',
            amount: 5000,
            target: 28,
            payout: 50000,
          ),
        ];
        await saveData();
      }
    } catch (e) {
      debugPrint('Data loading error: $e');
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'skssf_kuris',
      jsonEncode(kuris.map((k) => k.toJson()).toList()),
    );
  }

  void openKuri(Kuri k) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DetailsPage(
          kuri: k,
          save: saveData,
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SKSSF KURI MANAGER',
      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text(
            'SKSSF KURI MANAGER',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : kuris.isEmpty
                ? const Center(child: Text('കുറികൾ ലഭ്യമല്ല'))
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text(
                        'എന്റെ കുറികൾ',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),

                      ...kuris.map((k) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => openKuri(k),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  radius: 25,
                                  backgroundColor: Colors.green,
                                  child: Icon(
                                    Icons.account_balance_wallet,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        k.name,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text('തുക: ₹${k.amount}'),
                                      Text(
                                        'അംഗങ്ങൾ: ${k.members.length}',
                                      ),
                                      Text(
                                        'വിജയികൾ: ${k.winners.length}',
                                      ),
                                      Text(
                                        'ഫണ്ട്: ₹${k.balance}',
                                        style: const TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.green,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )),
                    ],
                  ),
      ),
    );
  }
}

class DetailsPage extends StatefulWidget {
  final Kuri kuri;
  final Future<void> Function() save;

  const DetailsPage({
    super.key,
    required this.kuri,
    required this.save,
  });

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  int selectedMonth = 0;

  Kuri get k => widget.kuri;

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> addMember() async {
    final c = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('അംഗത്തെ ചേർക്കുക'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'അംഗത്തിന്റെ പേര്',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('റദ്ദാക്കുക'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = c.text.trim();

              if (name.isEmpty) return;

              if (k.members.contains(name)) {
                message('ഈ അംഗം നേരത്തെ ചേർത്തിട്ടുണ്ട്');
                return;
              }

              setState(() => k.members.add(name));
              await widget.save();

              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('ചേർക്കുക'),
          ),
        ],
      ),
    );

    c.dispose();
  }

  Future<void> addFund() async {
    final c = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ഫണ്ട് ചേർക്കുക'),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'ലഭിച്ച തുക',
            prefixText: '₹ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('റദ്ദാക്കുക'),
          ),
          ElevatedButton(
            onPressed: () async {
              final value = int.tryParse(c.text);

              if (value == null || value <= 0) {
                message('ശരിയായ തുക നൽകുക');
                return;
              }

              setState(() {
                k.balance += value;
                k.history.add(
                  '${months[selectedMonth]} - '
                  'ഫണ്ട് ചേർത്തു: ₹$value',
                );
              });

              await widget.save();

              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('ചേർക്കുക'),
          ),
        ],
      ),
    );

    c.dispose();
  }

  Future<void> changePayout() async {
    final c = TextEditingController(
      text: k.payout.toString(),
    );

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ഒരാൾക്കുള്ള നറുക്ക് തുക'),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            prefixText: '₹ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('റദ്ദാക്കുക'),
          ),
          ElevatedButton(
            onPressed: () async {
              final value = int.tryParse(c.text);

              if (value == null || value <= 0) return;

              setState(() => k.payout = value);
              await widget.save();

              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('സേവ്'),
          ),
        ],
      ),
    );

    c.dispose();
  }

  Future<void> drawWinner({required bool manual}) async {
    final candidates = k.members
        .where((m) => !k.winners.contains(m))
        .toList();

    if (candidates.isEmpty) {
      message('വിജയിക്കാൻ അംഗങ്ങൾ ബാക്കിയില്ല');
      return;
    }

    if (k.balance < k.payout) {
      message(
        'ഫണ്ട് തികഞ്ഞിട്ടില്ല. '
        'ആവശ്യം ₹${k.payout}, നിലവിലുള്ളത് ₹${k.balance}',
      );
      return;
    }

    String? selected;

    if (manual) {
      selected = await showDialog<String>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, update) => AlertDialog(
            title: const Text('വിജയിയെ തിരഞ്ഞെടുക്കുക'),
            content: DropdownButton<String>(
              isExpanded: true,
              value: selected,
              hint: const Text('അംഗത്തെ തിരഞ്ഞെടുക്കുക'),
              items: candidates.map((m) {
                return DropdownMenuItem(
                  value: m,
                  child: Text(m),
                );
              }).toList(),
              onChanged: (v) => update(() => selected = v),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('റദ്ദാക്കുക'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, selected),
                child: const Text('തിരഞ്ഞെടുക്കുക'),
              ),
            ],
          ),
        ),
      );
    } else {
      selected = candidates[
        Random().nextInt(candidates.length)
      ];
    }

    if (selected == null || !mounted) return;

    final String winner = selected!;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('നറുക്ക് സ്ഥിരീകരിക്കുക'),
        content: Text(
          'വിജയി: $winner\n'
          'നറുക്ക് തുക: ₹${k.payout}\n'
          'ബാക്കി ഫണ്ട്: ₹${k.balance - k.payout}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('റദ്ദാക്കുക'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('സ്ഥിരീകരിക്കുക'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() {
      k.winners.add(winner);
      k.balance -= k.payout;
      k.history.add(
        '${months[selectedMonth]} - വിജയി: $winner | '
        'നൽകിയത്: ₹${k.payout}',
      );
    });

    await widget.save();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('വിജയി! 🎉'),
        content: Text(
          '${months[selectedMonth]}\n\n'
          '$winner\n\n'
          'നറുക്ക് തുക: ₹${k.payout}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('ശരി'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final remaining = k.members.length - k.winners.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(k.name),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.green.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '₹${k.amount}',
                    style: const TextStyle(
                      fontSize: 28,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text('അംഗങ്ങൾ: ${k.members.length}'),
                  Text('വിജയികൾ: ${k.winners.length}'),
                  Text('വിജയിക്കാൻ ബാക്കി: $remaining'),
                  Text('ഒരാൾക്കുള്ള നറുക്ക്: ₹${k.payout}'),
                  const Divider(),
                  const Text(
                    'നിലവിലെ ഫണ്ട് ബാലൻസ്',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '₹${k.balance}',
                    style: const TextStyle(
                      fontSize: 26,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          ElevatedButton.icon(
            onPressed: addMember,
            icon: const Icon(Icons.person_add),
            label: const Text('അംഗത്തെ ചേർക്കുക'),
          ),

          ElevatedButton.icon(
            onPressed: addFund,
            icon: const Icon(Icons.add_card),
            label: const Text('ഫണ്ട് ചേർക്കുക'),
          ),

          OutlinedButton.icon(
            onPressed: changePayout,
            icon: const Icon(Icons.edit),
            label: const Text('നറുക്ക് തുക മാറ്റുക'),
          ),

          const Divider(height: 30),

          const Text(
            'മാസത്തെ നറുക്കെടുപ്പ്',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          DropdownButton<int>(
            isExpanded: true,
            value: selectedMonth,
            items: List.generate(
              11,
              (i) => DropdownMenuItem(
                value: i,
                child: Text(months[i]),
              ),
            ),
            onChanged: (v) {
              if (v != null) {
                setState(() => selectedMonth = v);
              }
            },
          ),

          const Text(
            'ഫണ്ട് ലഭ്യമാകുന്നതനുസരിച്ച് നറുക്കെടുപ്പ് നടത്താം.',
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: () => drawWinner(manual: false),
                icon: const Icon(Icons.shuffle),
                label: const Text('ഓട്ടോ നറുക്ക്'),
              ),
              ElevatedButton.icon(
                onPressed: () => drawWinner(manual: true),
                icon: const Icon(Icons.person_search),
                label: const Text('മാനുവൽ നറുക്ക്'),
              ),
            ],
          ),

          const Divider(height: 30),

          const Text(
            'അംഗങ്ങളുടെ പട്ടിക',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          if (k.members.isEmpty)
            const Text('അംഗങ്ങളെ ചേർത്തിട്ടില്ല'),

          ...k.members.map((m) => ListTile(
            leading: Icon(
              k.winners.contains(m)
                  ? Icons.emoji_events
                  : Icons.person,
              color: k.winners.contains(m)
                  ? Colors.orange
                  : Colors.green,
            ),
            title: Text(m),
            subtitle: Text(
              k.winners.contains(m)
                  ? 'വിജയിച്ചു'
                  : 'വിജയിച്ചിട്ടില്ല',
            ),
          )),

          const Divider(height: 30),

          const Text(
            'ഫണ്ട് / നറുക്ക് ചരിത്രം',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          if (k.history.isEmpty)
            const Text('ചരിത്രം ലഭ്യമല്ല'),

          ...k.history.reversed.map((h) => ListTile(
            leading: const Icon(
              Icons.receipt_long,
              color: Colors.green,
            ),
            title: Text(h),
          )),
        ],
      ),
    );
  }
}
