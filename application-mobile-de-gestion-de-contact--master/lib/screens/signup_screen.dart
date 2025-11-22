import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController firstNameCtrl = TextEditingController();
  final TextEditingController lastNameCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  DateTime? dob;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Créer un compte')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: firstNameCtrl, decoration: const InputDecoration(labelText: 'Nom')),
            TextField(controller: lastNameCtrl, decoration: const InputDecoration(labelText: 'Prénom')),
            TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Mot de passe')),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(dob == null ? 'Date de naissance' : dob!.toLocal().toString().split(' ')[0]),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () async {
                    DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime(2000),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setState(() => dob = picked);
                  },
                  child: const Text('Choisir date'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (dob == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Veuillez choisir une date')));
                  return;
                }
                final msg = await auth.signUp(
                  firstName: firstNameCtrl.text.trim(),
                  lastName: lastNameCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  password: passCtrl.text.trim(),
                  dob: dob!,
                );
                if (msg != null) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                } else {
                  // ✅ redirection vers login après inscription
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Compte créé avec succès. Connectez-vous.')),
                  );
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LoginScreen(prefillEmail: emailCtrl.text.trim()),
                    ),
                  );
                }
              },
              child: auth.isLoading ? const CircularProgressIndicator() : const Text('S\'inscrire'),
            ),
          ],
        ),
      ),
    );
  }
}
