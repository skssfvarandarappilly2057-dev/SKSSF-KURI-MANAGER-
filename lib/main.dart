import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const KuriApp());
}

class KuriApp extends StatelessWidget {
  const KuriApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SKSSF KURI MANAGER',
      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class Kuri {
  String name;
  int amount;
  int months;
  List<String> members = [];
  List<String> winners = [];

  Kuri({
    required this.name,
    required this.amount,
    required this.months,
  });
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool malayalam = true;
  List<Kuri> kuris = [];

  String t(String ml, String en) => malayalam ? ml : en;

  void addKuri() {
    final name = TextEditingController();
    final amount = TextEditingController();
    final months = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('പുതിയ കുറി', 'New Kuri')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(
                labelText: t('കുറിയുടെ പേര്', 'Kuri Name'),
              ),
            ),
            TextField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: t('തുക', 'Amount'),
              ),
            ),
            TextField(
              controller: months,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: t('മാസങ്ങൾ', 'Months'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t('റദ്ദാക്കുക', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              final a = int.tryParse(amount.text);
              final m = int.tryParse(months.text);

              if (name.text.trim().isEmpty ||
                  a == null || a <= 0 ||
                  m == null || m <= 0) {
                return;
              }

              setState(() {
                kuris.add(Kuri(
                  name: name.text.trim(),
                  amount: a,
                  months: m,
                ));
              });
              Navigator.pop(ctx);
            },
            child: Text(t('ചേർക്കുക', 'Add')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: const Text(
          'SKSSF KURI MANAGER',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => malayalam = !malayalam);
            },
            child: Text(
              malayalam ? 'English' : 'മലയാളം',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('സ്വാഗതം', 'Welcome'),
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(t('എന്റെ കുറികൾ', 'My Kuris')),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: addKuri,
              icon: const Icon(Icons.add),
              label: Text(t('പുതിയ കുറി', 'Add New Kuri')),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: kuris.isEmpty
                  ? Center(
                      child: Text(
                        t('കുറികൾ ചേർത്തിട്ടില്ല',
                          'No Kuris Added Yet'),
                      ),
                    )
                  : ListView.builder(
                      itemCount: kuris.length,
                      itemBuilder: (context, i) {
                        final k = kuris[i];
                        return Card(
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
                              '₹${k.amount} | ${k.months} ${t('മാസം', 'Months')} | ${k.members.length} ${t('അംഗങ്ങൾ', 'Members')}',
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 18,
                            ),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => KuriDetailsPage(
                                    kuri: k,
                                    malayalam: malayalam,
                                  ),
                                ),
                              );
                              setState(() {});
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class KuriDetailsPage extends StatefulWidget {
  final Kuri kuri;
  final bool malayalam;

  const KuriDetailsPage({
    super.key,
    required this.kuri,
    required this.malayalam,
  });

  @override
  State<KuriDetailsPage> createState() => _KuriDetailsPageState();
}

class _KuriDetailsPageState extends State<KuriDetailsPage> {
  String t(String ml, String en) =>
      widget.malayalam ? ml : en;

  void addMember() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('അംഗത്തെ ചേർക്കുക', 'Add Member')),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: t('അംഗത്തിന്റെ പേര്', 'Member Name'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t('റദ്ദാക്കുക', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty) return;

              if (widget.kuri.members.contains(name)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(t(
                      'ഈ അംഗം നേരത്തെ ചേർത്തിട്ടുണ്ട്',
                      'Member already exists',
                    )),
                  ),
                );
                return;
              }

              setState(() {
                widget.kuri.members.add(name);
              });
              Navigator.pop(ctx);
            },
            child: Text(t('ചേർക്കുക', 'Add')),
          ),
        ],
      ),
    );
  }

  void drawWinner({required bool manual}) {
    final k = widget.kuri;

    if (k.members.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t(
            'ആദ്യം അംഗങ്ങളെ ചേർക്കുക',
            'Please add members first',
          )),
        ),
      );
      return;
    }

    final candidates = k.members
        .where((name) => !k.winners.contains(name))
        .toList();

    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t(
            'എല്ലാ അംഗങ്ങളും വിജയിച്ചിട്ടുണ്ട്',
            'All members have already won',
          )),
        ),
      );
      return;
    }

    if (manual) {
      String selected = candidates.first;

      showDialog(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, updateDialog) => AlertDialog(
            title: Text(t(
              'വിജയിയെ തിരഞ്ഞെടുക്കുക',
              'Select Winner',
            )),
            content: DropdownButton<String>(
              isExpanded: true,
              value: selected,
              items: candidates.map((name) {
                return DropdownMenuItem(
                  value: name,
                  child: Text(name),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  updateDialog(() => selected = value);
                }
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(t('റദ്ദാക്കുക', 'Cancel')),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  confirmWinner(selected, 'Manual');
                },
                child: Text(t(
                  'വിജയിയായി ഉറപ്പിക്കുക',
                  'Confirm Winner',
                )),
              ),
            ],
          ),
        ),
      );
    } else {
      final selected =
          candidates[Random().nextInt(candidates.length)];

      confirmWinner(selected, 'Automatic');
    }
  }

  void confirmWinner(String name, String method) {
    final k = widget.kuri;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('വിജയി', 'Winner')),
        content: Text(
          '${t('തിരഞ്ഞെടുത്ത അംഗം', 'Selected Member')}: $name\n'
          '${t('രീതി', 'Method')}: $method',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t('റദ്ദാക്കുക', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                k.winners.add(name);
              });
              Navigator.pop(ctx);
            },
            child: Text(t('സ്ഥിരീകരിക്കുക', 'Confirm')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final k = widget.kuri;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: Text(k.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '₹${k.amount}',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            Text(
              '${k.members.length} ${t('അംഗങ്ങൾ', 'Members')}',
            ),
            const SizedBox(height: 15),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: addMember,
                  icon: const Icon(Icons.person_add),
                  label: Text(t('അംഗത്തെ ചേർക്കുക', 'Add Member')),
                ),
                ElevatedButton.icon(
                  onPressed: () => drawWinner(manual: false),
                  icon: const Icon(Icons.shuffle),
                  label: Text(t('ഓട്ടോ നറുക്ക്', 'Automatic Draw')),
                ),
                ElevatedButton.icon(
                  onPressed: () => drawWinner(manual: true),
                  icon: const Icon(Icons.person_search),
                  label: Text(t('മാനുവൽ നറുക്ക്', 'Manual Selection')),
                ),
              ],
            ),
            const Divider(height: 30),
            Text(
              t('അംഗങ്ങളുടെ പട്ടിക', 'Members List'),
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            Expanded(
              child: ListView(
                children: k.members.map((name) {
                  final won = k.winners.contains(name);
                  return ListTile(
                    leading: Icon(
                      won ? Icons.emoji_events : Icons.person,
                      color: won ? Colors.orange : Colors.green,
                    ),
                    title: Text(name),
                    subtitle: won
                        ? Text(t('വിജയിച്ചു', 'Winner'))
                        : null,
                  );
                }).toList(),
              ),
            ),
            Text(
              t('വിജയികളുടെ ചരിത്രം', 'Winner History'),
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            if (k.winners.isEmpty)
              Text(t(
                'വിജയികൾ ഇതുവരെ ഇല്ല',
                'No winners yet',
              )),
            ...k.winners.asMap().entries.map((entry) {
              return ListTile(
                dense: true,
                leading: const Icon(
                  Icons.emoji_events,
                  color: Colors.orange,
                ),
                title: Text(entry.value),
                subtitle: Text(
                  '${t('നറുക്ക്', 'Draw')} ${entry.key + 1}',
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
