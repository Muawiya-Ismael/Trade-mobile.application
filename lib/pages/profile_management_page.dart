import 'package:flutter/material.dart';

import '../controllers/auth.dart';

Future<void> _handleLogout(BuildContext context) async {
  final authController = AuthController();
  await authController.signOut();

  Navigator.pushReplacementNamed(context, '/login');
}



class ProfileManagementPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text('My Profile'),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),

      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [

                CircleAvatar(
                  radius: 50,
                  backgroundColor: colorScheme.primaryContainer,
                  child: Icon(
                    Icons.person,
                    size: 60,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),

                SizedBox(height: 16),


                Text(
                  'Nassar',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),

                Text(
                  'nassar@gmail.com',
                  style: TextStyle(
                    fontSize: 16,
                    color: colorScheme.outline,
                  ),
                ),

                SizedBox(height: 30),
              ],
            ),
          ),

          _buildSectionTitle(context, 'Account Information'),

          _buildInfoCard(
            context,
            'Username',
            'Nassar',
            Icons.person_outline,
                () {

              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Edit Username'),
                  content: Text('This would open an edit screen'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('OK'),
                    ),
                  ],
                ),
              );
            },
          ),

          _buildInfoCard(
            context,
            'Email',
            'nassar@gmail.com',
            Icons.email_outlined,
                () {},
          ),

          _buildInfoCard(
            context,
            'Password',
            '••••••••',
            Icons.lock_outline,
                () {},
          ),

          SizedBox(height: 20),


          _buildSectionTitle(context, 'Help & Support'),

          _buildSimpleCard(
            context,
            'Contact Us',
            Icons.chat_bubble_outline,
                () {},
          ),

          _buildSimpleCard(
            context,
            'Frequently Asked Questions',
            Icons.help_outline,
                () {},
          ),

          _buildSimpleCard(
            context,
            'Privacy Policy',
            Icons.policy_outlined,
                () {},
          ),

          SizedBox(height: 30),


          ElevatedButton(
    onPressed: () => _handleLogout(context),

            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Log Out',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          SizedBox(height: 20),
        ],
      ),
    );
  }


  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10, top: 10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildInfoCard(
      BuildContext context,
      String title,
      String detail,
      IconData icon,
      VoidCallback onTap,
      ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      color: colorScheme.surfaceContainerLowest,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: ListTile(
        leading: Icon(icon, color: colorScheme.primary),
        title: Text(title),
        subtitle: Text(
          detail,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurface,
          ),
        ),
        trailing: Icon(Icons.edit, color: colorScheme.primary),
        onTap: onTap,
      ),
    );
  }


  Widget _buildSimpleCard(
      BuildContext context,
      String title,
      IconData icon,
      VoidCallback onTap,
      ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      color: colorScheme.surfaceContainerLowest,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: ListTile(
        leading: Icon(icon, color: colorScheme.primary),
        title: Text(title),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: colorScheme.outline),
        onTap: onTap,
      ),
    );
  }
}