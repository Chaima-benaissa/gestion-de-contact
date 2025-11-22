import 'package:flutter/material.dart';
import '../services/db_service.dart';

class ContactFormScreen extends StatefulWidget {
  final Map<String, dynamic>? contact;
  final int? ownerId;

  const ContactFormScreen({Key? key, this.contact, this.ownerId}) : super(key: key);

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.contact != null) {
      nameCtrl.text = widget.contact!['name'] ?? '';
      phoneCtrl.text = widget.contact!['phone'] ?? '';
      emailCtrl.text = widget.contact!['email'] ?? '';
      addressCtrl.text = widget.contact!['address'] ?? '';
      notesCtrl.text = widget.contact!['notes'] ?? '';
    }
  }

  Future<void> _saveContact() async {
    if (!_formKey.currentState!.validate()) return;

    final contactData = {
      'ownerId': widget.ownerId,
      'name': nameCtrl.text.trim(),
      'phone': phoneCtrl.text.trim(),
      'email': emailCtrl.text.trim(),
      'address': addressCtrl.text.trim(),
      'notes': notesCtrl.text.trim(),
      'updatedAt': DateTime.now().toIso8601String(),
      'createdAt': widget.contact != null ? widget.contact!['createdAt'] : DateTime.now().toIso8601String(),
    };

    if (widget.contact == null) {
      await DBService.instance.insertContact(contactData);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contact ajouté')));
    } else {
      await DBService.instance.updateContact(widget.contact!['id'], contactData);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contact modifié')));
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.contact != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Modifier Contact' : 'Ajouter Contact')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nom'), validator: (v) => v!.isEmpty ? 'Obligatoire' : null),
              TextFormField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Téléphone'), validator: (v) => v!.isEmpty ? 'Obligatoire' : null),
              TextFormField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
              TextFormField(controller: addressCtrl, decoration: const InputDecoration(labelText: 'Adresse')),
              TextFormField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes')),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveContact,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                child: Text(isEdit ? 'Modifier' : 'Ajouter', style: const TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
