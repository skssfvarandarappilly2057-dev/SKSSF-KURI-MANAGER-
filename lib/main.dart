import 'package:flutter/material.dart';

void main() {
  runApp(const KuriManagerApp());
}

class KuriManagerApp extends StatelessWidget {
  const KuriManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SKSSF KURI MANAGER',
      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
      ),
      home: const KuriHomePage(),
    );
  }
}

class Kuri {
  final String name;
  final int amount;
  final int members;
  final int months;

  Kuri({
    required this.name,
    required this.amount,
    required this.members,
    required this.months,
  });
}

class KuriHomePage extends StatefulWidget {
  const KuriHomePage({super.key});

  @override
  State<KuriHomePage> createState() => _KuriHomePageState();
}

class _KuriHomePageState extends State<KuriHomePage> {
  bool isMalayalam = true;
  final List<Kuri> kuris = [];

  String getText(String ml, String en) {
    return isMalayalam ? ml : en;
  }

  void addKuri() {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final membersController = TextEditingController();
    final monthsController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(getText('പുതിയ കുറി', 'New Kuri')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: getText('കുറിയുടെ പേര്', 'Kuri Name'),
                ),
              ),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: getText('തുക (₹)', 'Amount (₹)'),
                ),
              ),
              TextField(
                controller: membersController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: getText('അംഗങ്ങളുടെ എണ്ണം', 'Number of Members'),
                ),
              ),
              TextField(
                controller: monthsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: getText('മാസങ്ങൾ', 'Duration in Months'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(getText('റദ്ദാക്കുക', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = int.tryParse(amountController.text);
              final members = int.tryParse(membersController.text);
              final months = int.tryParse(monthsController.text);

              if (nameController.text.trim().isEmpty ||
                  amount == null || amount <= 0 ||
                  members == null || members <= 0 ||
                  months == null || months <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(getText(
                      'ശരിയായ വിവരങ്ങൾ നൽകുക',
                      'Please enter valid details',
                    )),
                  ),
                );
                return;
              }

              setState(() {
                kuris.add(Kuri(
                  name: nameController.text.trim(),
                  amount: amount,
                  members: members,
                  months: months,
                ));
              });

              Navigator.pop(context);
            },
            child: Text(getText('ചേർക്കുക', 'Add')),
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
              setState(() {
                isMalayalam = !isMalayalam;
              });
            },
            child: Text(
              isMalayalam ? 'English' : 'മലയാളം',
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
              getText('സ്വാഗതം', 'Welcome'),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              getText(
                'നിങ്ങളുടെ കുറികൾ ഇവിടെ നിയന്ത്രിക്കാം',
                'Manage all your Kuris here',
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  getText('എന്റെ കുറികൾ', 'My Kuris'),
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: addKuri,
                  icon: const Icon(Icons.add),
                  label: Text(getText('പുതിയ കുറി', 'New Kuri')),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: kuris.isEmpty
                  ? Center(
                      child: Text(
                        getText(
                          'ഇതുവരെ കുറികൾ ചേർത്തിട്ടില്ല',
                          'No Kuris added yet',
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: kuris.length,
                      itemBuilder: (context, index) {
                        final kuri = kuris[index];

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
                              kuri.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '₹${kuri.amount} | ${kuri.members} ${getText('അംഗങ്ങൾ', 'Members')} | ${kuri.months} ${getText('മാസം', 'Months')}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () {
                                setState(() {
                                  kuris.removeAt(index);
                                });
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addKuri,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(getText('കുറി ചേർക്കുക', 'Add Kuri')),
      ),
    );
  }
}
