import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'contacts_screen.dart';
import 'contact_form_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(user?.role == 'admin' ? 'Admin - Contacts' : 'Mes Contacts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              auth.signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: ContactsScreen(ownerId: user!.role == 'admin' ? null : user.id),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ContactFormScreen(ownerId: user.role == 'admin' ? null : user.id)),
          ).then((value) {
            // refresh handled by ContactFormScreen
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
