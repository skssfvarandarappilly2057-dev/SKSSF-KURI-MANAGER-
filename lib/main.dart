import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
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
  int balance;
  List<String> members;
  List<String> winners;
  List<int> schedule;

  Kuri({
    required this.name,
    required this.amount,
    required this.target,
    this.balance = 0,
    List<String>? members,
    List<String>? winners,
    List<int>? schedule,
  })  : members = members ?? [],
        winners = winners ?? [],
        schedule = schedule ?? List.filled(11, 0);

  Map<String, dynamic> toJson() => {
    'name': name,
    'amount': amount,
    'target': target,
    'balance': balance,
    'members': members,
    'winners': winners,
    'schedule': schedule,
  };

  factory Kuri.fromJson(Map<String, dynamic> j) => Kuri(
    name: j['name'],
    amount: j['amount'],
    target: j['target'],
    balance: j['balance'] ?? 0,
    members: List<String>.from(j['members']),
    winners: List<String>.from(j['winners']),
    schedule: List<int>.from(j['schedule']),
  );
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
          balance: 72000,
          schedule: [0, 4, 3, 2, 2, 3, 2, 2, 3, 2, 4],
        ),
        Kuri(
          name: '3000 രൂപ കുറി',
          amount: 3000,
          target: 36,
        ),
        Kuri(
          name: '5000 രൂപ കുറി',
          amount: 5000,
          target: 28,
        ),
      ];
      await saveData();
    }

    if (mounted) setState(() => loading = false);
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'skssf_kuris',
      jsonEncode(kuris.map((k) => k.toJson()).toList()),
    );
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
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Colors.green,
                        child: Icon(
                          Icons.account_balance_wallet,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        k.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '₹${k.amount} | ${k.members.length}/${k.target} അംഗങ്ങൾ | ${k.winners.length} വിജയികൾ',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailsPage(
                              kuri: k,
                              save: saveData,
                            ),
                          ),
                        );
                        setState(() {});
                      },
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

  Future<void> addMember() async {
    final c = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('അംഗത്തെ ചേർക്കുക'),
        content: TextField(
          controller: c,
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
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('ഈ അംഗം നേരത്തെ ചേർത്തിട്ടുണ്ട്'),
                  ),
                );
                return;
              }
              if (k.members.length >= k.target) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('അംഗങ്ങളുടെ എണ്ണം പൂർത്തിയായി'),
                  ),
                );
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
  }

  Future<void> editSchedule() async {
    final c = TextEditingController(
      text: k.schedule[selectedMonth].toString(),
    );

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${months[selectedMonth]} - നറുക്കുകൾ'),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'നറുക്കുകളുടെ എണ്ണം',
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
              if (value == null || value < 0) return;

              final total = k.schedule.fold<int>(0, (a, b) => a + b)
                  - k.schedule[selectedMonth] + value;

              if (total > k.target) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('ആകെ നറുക്കുകൾ അംഗങ്ങളുടെ എണ്ണത്തേക്കാൾ കൂടുതലാണ്'),
                  ),
                );
                return;
              }

              setState(() => k.schedule[selectedMonth] = value);
              await widget.save();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('സേവ്'),
          ),
        ],
      ),
    );
  }

  Future<void> drawWinner({required bool manual}) async {
    final candidates = k.members
        .where((m) => !k.winners.contains(m))
        .toList();

    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('വിജയിക്കാൻ അംഗങ്ങൾ ബാക്കിയില്ല')),
      );
      return;
    }

    if (k.winners.length >= k.target) return;

    final monthLimit = k.schedule[selectedMonth];
    final monthWon = k.winners.length -
        k.schedule.take(selectedMonth).fold<int>(0, (a, b) => a + b);

    if (monthWon >= monthLimit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ഈ മാസത്തെ നറുക്കുകൾ പൂർത്തിയായി')),
      );
      return;
    }

    String? selected;

    if (manual) {
      selected = candidates.first;

      selected = await showDialog<String>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, update) => AlertDialog(
            title: const Text('വിജയിയെ തിരഞ്ഞെടുക്കുക'),
            content: DropdownButton<String>(
              isExpanded: true,
              value: selected,
              items: candidates.map((m) => DropdownMenuItem(
                value: m,
                child: Text(m),
              )).toList(),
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
      selected = candidates[Random().nextInt(candidates.length)];
    }

    if (selected == null || !mounted) return;

    setState(() => k.winners.add(selected!));
    await widget.save();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('വിജയി! 🎉'),
        content: Text(
          '${months[selectedMonth]}\n\n$selected',
          style: const TextStyle(
            fontSize: 22,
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
    final total = k.schedule.fold<int>(0, (a, b) => a + b);

    return Scaffold(
      appBar: AppBar(
        title: Text(k.name),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '₹${k.amount}',
            style: const TextStyle(
              fontSize: 28,
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text('അംഗങ്ങൾ: ${k.members.length}/${k.target}'),
          Text('വിജയികൾ: ${k.winners.length}/${k.target}'),
          Text('ആകെ നറുക്കുകൾ: $total/${k.target}'),
          Text('ആരംഭ ഫണ്ട് ബാലൻസ്: ₹${k.balance}'),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: addMember,
            icon: const Icon(Icons.person_add),
            label: const Text('അംഗത്തെ ചേർക്കുക'),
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
            items: List.generate(11, (i) => DropdownMenuItem(
              value: i,
              child: Text(months[i]),
            )),
            onChanged: (v) {
              if (v != null) setState(() => selectedMonth = v);
            },
          ),
          Text('ഈ മാസത്തെ നറുക്കുകൾ: ${k.schedule[selectedMonth]}'),
          ElevatedButton.icon(
            onPressed: editSchedule,
            icon: const Icon(Icons.edit),
            label: const Text('മാസത്തെ നറുക്ക് എണ്ണം മാറ്റുക'),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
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
              k.winners.contains(m) ? 'വിജയിച്ചു' : 'വിജയിച്ചിട്ടില്ല',
            ),
          )),
          const Divider(height: 25),
          const Text(
            'വിജയികളുടെ ചരിത്രം',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          ...k.winners.asMap().entries.map((e) => ListTile(
            leading: const Icon(
              Icons.emoji_events,
              color: Colors.orange,
            ),
            title: Text(e.value),
            subtitle: Text('നറുക്ക് ${e.key + 1}'),
          )),
        ],
      ),
    );
  }
}
