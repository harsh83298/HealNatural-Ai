import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  final VoidCallback toggleTheme;

  const HomePage({super.key, required this.toggleTheme});

  @override
  _HomePageState createState() => _HomePageState(); 
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      drawer: Drawer(
        backgroundColor:
            theme.brightness == Brightness.dark ? Colors.grey[800] : Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: theme.brightness == Brightness.dark
                    ? Colors.black54
                    : Colors.blueAccent,
              ),
              child: const Text(
                'Menu',
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.spa),
              title: const Text('Home Made Remedies'),
              onTap: () {
                Navigator.pushNamed(context, '/remedies');
              },
            ),
            ListTile(
              leading: const Icon(Icons.local_pharmacy),
              title: const Text('Nearby Medical Store'),
              onTap: () {
                Navigator.pushNamed(context, '/medical_store');
              },
            ),
            ListTile(
              leading: const Icon(Icons.local_hospital),
              title: const Text('Nearby Clinic'),
              onTap: () {
                Navigator.pushNamed(context, '/clinic');
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.account_circle),
              title: const Text('Profile'),
              onTap: () {
                Navigator.pushNamed(context, '/profile');
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: const Text('Sign Out'),
              onTap: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/signin',
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text('Welcome to MedicalApp'),
        backgroundColor:
            theme.brightness == Brightness.dark ? Colors.black87 : Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            tooltip: 'Toggle Dark Mode',
            onPressed: widget.toggleTheme,
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/bg.jpg',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(color: Colors.red); // shows red if image fails to load
            },
          ),
          Container(
            color: Colors.black.withOpacity(0.3), // Optional overlay
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.only(left: 800), // Shift the Row to the right by 40px
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start, // Keep left alignment
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Opacity(
          opacity: 1,
          child: _buildLargeFeatureBox(
            context,
            icon: Icons.spa,
            title: "Home Remedies",
            color: Colors.greenAccent,
            route: '/remedies',
          ),
        ),
                  const SizedBox(width: 24),
        Opacity(
          opacity: 1,
          child: _buildLargeFeatureBox(
            context,
            icon: Icons.local_pharmacy,
            title: "Nearby Medical",
            color: Colors.orangeAccent,
            route: '/medical_store',
          ),
        ),
         const SizedBox(width: 24),
        Opacity(
          opacity: 1,
          child: _buildLargeFeatureBox(
            context,
            icon: Icons.local_hospital,
            title: "Nearby Clinic",
            color: Colors.redAccent,
            route: '/clinic',
          ),
        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLargeFeatureBox(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required String route,
  }) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        width: 110,
        height: 180,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.25),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.white.withOpacity(0),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.white),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
