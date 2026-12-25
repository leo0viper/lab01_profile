import 'package:flutter/material.dart';

import '../models/book.dart';
import '../validators.dart';

/// Add: a Form with two fields (title, pages) that use lib/validators.dart.
/// TODO(P2) show the error under each field; Save only when the form is valid
/// TODO(P4) Save pops a Book back to Home
/// TODO(P6) release what you create in this State
class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _pagesController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _pagesController.dispose();
    super.dispose();
  }

  void _saveBook() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final cleanTitle = _titleController.text.trim();
    final pageCount = int.parse(_pagesController.text.trim());
    Navigator.pop(context, Book(cleanTitle, pageCount));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('เพิ่มหนังสือ')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'ชื่อหนังสือ'),
                textInputAction: TextInputAction.next,
                validator: validateTitle,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pagesController,
                decoration: const InputDecoration(labelText: 'จำนวนหน้า'),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                validator: validatePages,
                onFieldSubmitted: (_) => _saveBook(),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saveBook,
                child: const Text('บันทึก'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}