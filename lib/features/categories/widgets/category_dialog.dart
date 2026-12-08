import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/validators.dart';

/// Dialog used for both adding and editing a category name.
/// Returns the entered name via `Get.back(result: name)`.
class CategoryDialog extends StatelessWidget {
  final String title;
  final String? initialName;

  const CategoryDialog({
    super.key,
    required this.title,
    this.initialName,
  });

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final textController = TextEditingController(text: initialName ?? '');

    return AlertDialog(
      title: Text(title),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: textController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Category name',
            border: OutlineInputBorder(),
          ),
          validator: Validators.required,
          onFieldSubmitted: (value) {
            if (formKey.currentState!.validate()) {
              Get.back(result: value.trim());
            }
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              Get.back(result: textController.text.trim());
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
