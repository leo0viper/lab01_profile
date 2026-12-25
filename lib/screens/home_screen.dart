import 'package:flutter/material.dart';

import '../config.dart';
import '../models/book.dart';
import 'add_screen.dart';
import 'detail_screen.dart';

/// Home: shows the reading log.
/// TODO(P1) AppBar title contains studentId · empty-state text when the list is empty
/// TODO(P3) each row is a Row (not ListTile): CircleAvatar(pages) · title · status icon
/// counter "อ่านจบ m/n เล่ม" · a very long title must not overflow
/// TODO(P4) FAB opens AddScreen and waits for the Book it pops
/// TODO(P5) tapping a row opens DetailScreen(book: ...) and waits for true
/// TODO(P6) decide where the list lives
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Book> _books = [];

  int get _doneCount => _books.where((book) => book.finished).length;

  Future<void> _openAddScreen() async {
    final created = await Navigator.push<Book>(
      context,
      MaterialPageRoute(builder: (_) => const AddScreen()),
    );
    if (!mounted) return;
    if (created == null) return;
    setState(() {
      _books.add(created);
    });
  }

  Future<void> _openDetailScreen(Book book) async {
    final markedDone = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(book: book)),
    );
    if (!mounted) return;
    if (markedDone != true) return;
    setState(() => book.finished = true);
  }

  Widget _buildBookRow(Book book) {
    final textStyle = TextStyle(
      decoration: book.finished ? TextDecoration.lineThrough : null,
    );
    return InkWell(
      onTap: () => _openDetailScreen(book),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(child: Text('${book.pages}')),
            const SizedBox(width: 12),
            Expanded(
              child: Text(book.title, style: textStyle),
            ),
            const SizedBox(width: 12),
            Icon(
              book.finished ? Icons.check_circle : Icons.menu_book,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('บันทึกการอ่าน · $studentId')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('อ่านจบ $_doneCount/${_books.length} เล่ม'),
          ),
          Expanded(
            child: _books.isEmpty
                ? const Center(
                    child: Text('ยังไม่มีหนังสือ กด + เพื่อเพิ่ม'),
                  )
                : ListView.builder(
                    itemCount: _books.length,
                    itemBuilder: (_, index) => _buildBookRow(_books[index]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddScreen,
        tooltip: 'เพิ่มหนังสือ',
        child: const Icon(Icons.add),
      ),
    );
  }
}