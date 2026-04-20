import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rent_me_lao/screens/history_screen.dart';
import '../providers/auth_provider.dart';
import 'edit_profile_screen.dart';
import 'auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = auth.profile;
    const Color dustyPink = Color(0xFFD291BC);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 60),
            const Center(
              child: CircleAvatar(
                radius: 60,
                backgroundColor: dustyPink,
                child: Icon(Icons.person, size: 60, color: Colors.white),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              profile?['username'] ?? 'Guest User',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            Text(profile?['email'] ?? '', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 30),
            _buildMenuItem(Icons.book, 'My Bookings', () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const HistoryScreen()));
            }),
            _buildMenuItem(Icons.payment, 'Payment Methods', () {}),
            _buildMenuItem(Icons.edit, 'Edit Profile', () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen()));
            }),
            _buildMenuItem(Icons.help, 'Help Center', () {}),
            _buildMenuItem(Icons.exit_to_app, 'Log Out', () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFD291BC)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
