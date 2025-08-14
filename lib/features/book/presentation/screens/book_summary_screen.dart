import 'package:ai_book_app/core/app/di/injection_auth_container.dart';
import 'package:ai_book_app/features/book/presentation/controller/book_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'detail_screen.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final _titleCtrl = TextEditingController();
  final _authorCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late final BookController c;

  @override
  void initState() {
    super.initState();
    c = Get.put<BookController>(locator<BookController>());
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorCtrl.dispose();
    super.dispose();
  }

  void _summarize() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    try {
      await c.getBookSummary(
        book: _titleCtrl.text.trim(),
        author: _authorCtrl.text.trim(),
      );
    } catch (e) {
      Get.snackbar(
        'Xatolik',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7FF), // pastel light background
      appBar: AppBar(
        title: const Text('Smart Book Notes'),
        centerTitle: true,
        backgroundColor: Colors.pinkAccent,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            onPressed: () => Get.toNamed('/history'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.pinkAccent.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildTextField(
                      controller: _titleCtrl,
                      label: 'Book title',
                      hint: 'e.g. Atomic Habits',
                      icon: Icons.menu_book_rounded,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _authorCtrl,
                      label: 'Author (optional)',
                      hint: 'e.g. James Clear',
                      icon: Icons.person_rounded,
                    ),
                    const SizedBox(height: 18),
                    Obx(() {
                      return ElevatedButton(
                        onPressed: c.isLoading.value ? null : _summarize,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pinkAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        child: c.isLoading.value
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                '✨ Generate Summary',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Obx(() {
              if (c.summaries.isEmpty) {
                return _buildEmptyState();
              }
              final last = c.summaries.last;
              return _buildResultCard(
                title: last.title ?? '',
                author: last.author ?? '',
                summary: last.summary ?? '',
                rating: last.rating ?? 0,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.pink.shade50,
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Colors.pinkAccent),
        prefixIcon: Icon(icon, color: Colors.pinkAccent),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        const SizedBox(height: 40),
        Icon(Icons.auto_stories, size: 80, color: Colors.pinkAccent.shade100),
        const SizedBox(height: 8),
        Text(
          'Enter book details to generate notes',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.pinkAccent,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildResultCard({
    required String title,
    required String author,
    required String summary,
    required int rating,
  }) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 6,
      shadowColor: Colors.pinkAccent.withOpacity(0.2),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Colors.pink),
            ),
            if (author.isNotEmpty)
              Text(
                author,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            const SizedBox(height: 10),
            Text(
              summary.length > 200
                  ? '${summary.substring(0, 200)}...'
                  : summary,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 10),
            _buildStarRating(rating),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.pinkAccent,
                ),
                onPressed: () {
                  Get.to(() => DetailScreen(
                        image: '',
                        title: title,
                        author: author,
                        summary: summary,
                        rating: rating,
                      ));
                },
                child: const Text('Read More →'),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildStarRating(int rating) {
    return Row(
      children: List.generate(
        5,
        (i) => Icon(
          i < rating ? Icons.star_rounded : Icons.star_border_rounded,
          color: Colors.amber,
          size: 20,
        ),
      ),
    );
  }
}
