import 'package:flutter/material.dart';
import '../services/db_service.dart';
import 'contact_form_screen.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class ContactsScreen extends StatefulWidget {
  final int? ownerId; // null pour admin = voir tous
  const ContactsScreen({Key? key, this.ownerId}) : super(key: key);

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  List<Map<String, dynamic>> contacts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    setState(() => isLoading = true);
    final data = await DBService.instance.getContacts(ownerId: widget.ownerId);
    setState(() {
      contacts = data;
      isLoading = false;
    });
  }

  Future<void> _openForm({Map<String, dynamic>? contact}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ContactFormScreen(contact: contact, ownerId: widget.ownerId),
      ),
    );
    if (result == true) _loadContacts();
  }

  Future<void> _deleteContact(Map<String, dynamic> contact) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer Contact'),
        content: Text('Voulez-vous supprimer ${contact['name']} ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirm == true) {
      await DBService.instance.deleteContact(contact['id']);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contact supprimé')));
      _loadContacts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final isAdmin = auth.currentUser?.role == 'admin';

    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (contacts.isEmpty) return const Center(child: Text('Aucun contact trouvé'));

    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: contacts.length,
      itemBuilder: (_, i) {
        final c = contacts[i];

        // Si user normal, afficher seulement name + phone
        final subtitle = isAdmin
            ? '${c['phone']} \n${c['email'] ?? ''} \n${c['address'] ?? ''} \n${c['notes'] ?? ''}'
            : c['phone'];

        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            title: Text(c['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            subtitle: Text(subtitle),
            isThreeLine: isAdmin,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(icon: const Icon(Icons.edit, color: Colors.indigo), onPressed: () => _openForm(contact: c)),
                IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteContact(c)),
              ],
            ),
          ),
        );
      },
    );
  }
}
