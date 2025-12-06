import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'providers/main_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => MainProvider())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SpendZen',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Listen for incoming URLs (Share Intent)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<MainProvider>(context, listen: false);
      provider.addListener(() {
        if (provider.pendingUrl != null && mounted) {
          _showAddDialog(context, provider.pendingUrl!);
        }
      });
    });
  }

  void _showAddDialog(BuildContext context, String url) {
    final moodController = TextEditingController();

    // Check if dialog is already open? For MVP rely on modal behavior
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text("Impulse Detected!"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "You are trying to view:\n$url",
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Text("Take a breath. How are you feeling right now?"),
            TextField(
              controller: moodController,
              decoration: const InputDecoration(
                hintText: "e.g. Bored, Stressed, Excited",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Provider.of<MainProvider>(
                context,
                listen: false,
              ).clearSharedUrl();
              Navigator.pop(ctx);
            },
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () {
              final mood = moodController.text;
              Provider.of<MainProvider>(
                context,
                listen: false,
              ).addItem(url, mood);
              Provider.of<MainProvider>(
                context,
                listen: false,
              ).clearSharedUrl();
              Navigator.pop(ctx);
            },
            child: const Text("Lock It Away"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SpendZen')),
      body: Consumer<MainProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.items.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.savings_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text("No locked items. You are saving money!"),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: provider.items.length,
            itemBuilder: (context, index) {
              final item = provider.items[index];
              final unlockDate = DateTime.fromMillisecondsSinceEpoch(
                item['unlock_date'],
              );
              final isLocked = DateTime.now().isBefore(unlockDate);
              final timeLeft = unlockDate.difference(DateTime.now());

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading:
                      item['image_path'] != null &&
                          item['image_path'].toString().isNotEmpty
                      ? Image.network(
                          item['image_path'],
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) =>
                              const Icon(Icons.image_not_supported),
                        )
                      : const Icon(Icons.shopping_bag),
                  title: Text(
                    item['title'] ?? 'Unknown Item',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    isLocked
                        ? "Locked for ${timeLeft.inHours}h ${timeLeft.inMinutes % 60}m"
                        : "Ready to decide!",
                  ),
                  trailing: isLocked
                      ? const Icon(Icons.lock, color: Colors.red)
                      : const Icon(Icons.lock_open, color: Colors.green),
                  onTap: () {
                    if (!isLocked) {
                      // Allow delete or "buy" (launch url)
                      // For now just delete
                      provider.deleteItem(item['id']);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Decision made! Item removed."),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "Cool down! Available at ${DateFormat('MMM d, h:mm a').format(unlockDate)}",
                          ),
                        ),
                      );
                    }
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Debug manual add
          _showAddDialog(context, "https://example.com/product");
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
