import 'package:ai_book_app/features/auth/presintitation/screens/login_screen.dart';
import 'package:ai_book_app/features/book/presentation/controller/book_controller.dart';
import 'package:ai_book_app/features/book/presentation/screens/detail_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

enum HistorySort { newest, rating }

class _HistoryScreenState extends State<HistoryScreen> {
  late final BookController c;
  final _searchCtrl = TextEditingController();
  HistorySort _sort = HistorySort.newest;

  @override
  void initState() {
    super.initState();
    c = Get.find<BookController>();
    _searchCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<dynamic> _filtered() {
    final q = _searchCtrl.text.trim().toLowerCase();
    final list = c.summaries.toList();

    final filtered = q.isEmpty
        ? list
        : list.where((e) {
            final title = (e.title ?? '').toLowerCase();
            final author = (e.author ?? '').toLowerCase();
            final summary = (e.summary ?? '').toLowerCase();
            return title.contains(q) || author.contains(q) || summary.contains(q);
          }).toList();

    if (_sort == HistorySort.rating) {
      filtered.sort((a, b) {
        final ar = int.tryParse('${a.rating}') ?? 0;
        final br = int.tryParse('${b.rating}') ?? 0;
        return br.compareTo(ar);
      });
    }
    return filtered;
  }

  void _confirmClearAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Tarixni tozalash'),
        content: const Text('Barcha saqlangan kitoblar o‘chiriladi. Davom etasizmi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Bekor qilish'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tozalash'),
          ),
        ],
      ),
    );
    if (ok == true) c.clearAll();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blueAccent, Colors.orangeAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          '📚 Kitob Tarixi',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'Chiqish',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Get.offAll(() => const LoginScreen());
            },
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
          ),
          IconButton(
            tooltip: 'Barchasini o‘chirish',
            onPressed: _confirmClearAll,
            icon: const Icon(Icons.delete_forever_rounded, color: Colors.white),
          ),
        ],
      ),
      body: Column(
        children: [
          // Qidirish qismi
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: 'Qidirish...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<HistorySort>(
                  tooltip: 'Saralash',
                  onSelected: (v) => setState(() => _sort = v),
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: HistorySort.newest,
                      child: Text('Eng yangi'),
                    ),
                    const PopupMenuItem(
                      value: HistorySort.rating,
                      child: Text('Reyting bo‘yicha'),
                    ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Icon(
                      _sort == HistorySort.rating
                          ? Icons.star_rate_rounded
                          : Icons.schedule_rounded,
                      color: Colors.orange,
                    ),
                  ),
                )
              ],
            ),
          ),
          // List qismi
          Expanded(
            child: Obx(() {
              if (c.summaries.isEmpty) {
                return _EmptyHistory(theme: theme);
              }
              final items = _filtered();
              if (items.isEmpty) {
                return const Center(child: Text("❌ Hech narsa topilmadi"));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final e = items[i];
                  return Card(
                    color: Colors.white,
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          "https://image.pollinations.ai/prompt/${e.summary}",
                          height: 80,
                          width: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 80,
                            width: 60,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.book_rounded, color: Colors.grey),
                          ),
                        ),
                      ),
                      title: Text(
                        e.title ?? "No title",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if ((e.author ?? '').isNotEmpty)
                            Text(
                              e.author!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          const SizedBox(height: 4),
                          Row(
                            children: List.generate(
                              5,
                              (idx) => Icon(
                                idx < (int.tryParse('${e.rating}') ?? 0)
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                color: Colors.amber,
                                size: 18,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            e.summary ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      onTap: () {
                        Get.to(() => DetailScreen(
                              image: "https://image.pollinations.ai/prompt/${e.summary}",
                              title: e.title ?? '',
                              author: e.author ?? '',
                              summary: e.summary ?? '',
                              rating: int.tryParse('${e.rating}') ?? 0,
                            ));
                      },
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.theme});
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_rounded, size: 90, color: Colors.orange.withOpacity(0.6)),
          const SizedBox(height: 12),
          Text(
            '📖 Hali hech narsa yo‘q',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Bu yerda kitoblaringiz tarixi ko‘rinadi.',
            style: TextStyle(color: Colors.grey.shade600),
          )
        ],
      ),
    );
  }
}
