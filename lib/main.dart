
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  runApp(const NexChatApp());
}

class NexChatApp extends StatefulWidget {
  const NexChatApp({super.key});

  @override
  State<NexChatApp> createState() => _NexChatAppState();
}

class _NexChatAppState extends State<NexChatApp> {
  ThemeMode themeMode = ThemeMode.dark;
  String profileName = 'NEXCHAT User';

  void changeTheme(bool isDark) {
    setState(() {
      themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void changeName(String name) {
    setState(() {
      profileName = name;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEXCHAT',
      themeMode: themeMode,

      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF080B14),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF7357FF),
          secondary: Color(0xFF7357FF),
        ),
      ),

      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF4F5FA),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF7357FF),
          secondary: Color(0xFF7357FF),
        ),
      ),

      home: HomePage(
        profileName: profileName,
        onThemeChanged: changeTheme,
        onProfileChanged: changeName,
        isDark: themeMode == ThemeMode.dark,
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final String profileName;
  final Function(bool) onThemeChanged;
  final Function(String) onProfileChanged;
  final bool isDark;

  const HomePage({
    super.key,
    required this.profileName,
    required this.onThemeChanged,
    required this.onProfileChanged,
    required this.isDark,
  });

  final List<Map<String, String>> chats = const [
    {
      'name': 'Alex',
      'message': 'Hey! Welcome to NEXCHAT',
      'time': '08:30'
    },
    {
      'name': 'John',
      'message': 'How are you?',
      'time': '08:15'
    },
    {
      'name': 'Michael',
      'message': 'See you soon!',
      'time': 'Yesterday'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF101525),
        foregroundColor: Colors.white,
        title: const Text(
          'NEXCHAT',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Search feature coming soon'),
                ),
              );
            },
            icon: const Icon(Icons.search),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsPage(
                    profileName: profileName,
                    isDark: isDark,
                    onThemeChanged: onThemeChanged,
                    onProfileChanged: onProfileChanged,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Messages',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: chats.length,
              itemBuilder: (context, index) {
                final chat = chats[index];

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    radius: 27,
                    backgroundColor: const Color(0xFF7357FF),
                    child: Text(
                      chat['name']![0],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                      ),
                    ),
                  ),
                  title: Text(
                    chat['name']!,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(chat['message']!),
                  trailing: Text(
                    chat['time']!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF7357FF),
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('New Chat feature coming soon'),
            ),
          );
        },
        child: const Icon(Icons.chat),
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  final String profileName;
  final bool isDark;
  final Function(bool) onThemeChanged;
  final Function(String) onProfileChanged;

  const SettingsPage({
    super.key,
    required this.profileName,
    required this.isDark,
    required this.onThemeChanged,
    required this.onProfileChanged,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late bool darkMode;
  bool notifications = true;

  @override
  void initState() {
    super.initState();
    darkMode = widget.isDark;
  }

  void editProfile() {
    final controller = TextEditingController(
      text: widget.profileName,
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profile'),
        content: TextField(
          controller: controller,
          maxLength: 30,
          decoration: const InputDecoration(
            labelText: 'Your Name',
            prefixIcon: Icon(Icons.person),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = controller.text.trim();

              if (name.isNotEmpty) {
                widget.onProfileChanged(name);
                setState(() {});
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void showPrivacy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy & Security'),
        content: const Text(
          'Your privacy matters to NEXCHAT.\n\n'
          'Account security, password management '
          'and privacy controls will be connected '
          'with Firebase in future updates.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void logout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Are you sure you want to logout?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Firebase logout will be connected later.',
                  ),
                ),
              );
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = const Color(0xFF7357FF),
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 5,
      ),
      leading: CircleAvatar(
        backgroundColor: iconColor.withValues(alpha: 0.15),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(subtitle),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 15,
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF101525),
        foregroundColor: Colors.white,
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: ListView(
        children: [
          const SizedBox(height: 25),

          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 42,
                  backgroundColor: Color(0xFF7357FF),
                  child: Icon(
                    Icons.person,
                    size: 45,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.profileName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'NEXCHAT Account',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              'ACCOUNT',
              style: TextStyle(
                color: Color(0xFF7357FF),
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),

          settingsTile(
            icon: Icons.person_outline,
            title: 'Edit Profile',
            subtitle: 'Change your profile name',
            onTap: editProfile,
          ),

          const Divider(indent: 18, endIndent: 18),

          const Padding(
            padding: EdgeInsets.all(18),
            child: Text(
              'PREFERENCES',
              style: TextStyle(
                color: Color(0xFF7357FF),
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),

          SwitchListTile(
            secondary: const CircleAvatar(
              backgroundColor: Color(0x267357FF),
              child: Icon(
                Icons.dark_mode,
                color: Color(0xFF7357FF),
              ),
            ),
            title: const Text('Dark Mode'),
            subtitle: const Text('Change app appearance'),
            value: darkMode,
            activeThumbColor: const Color(0xFF7357FF),
            onChanged: (value) {
              setState(() => darkMode = value);
              widget.onThemeChanged(value);
            },
          ),

          SwitchListTile(
            secondary: const CircleAvatar(
              backgroundColor: Color(0x267357FF),
              child: Icon(
                Icons.notifications_active,
                color: Color(0xFF7357FF),
              ),
            ),
            title: const Text('Notifications'),
            subtitle: const Text(
              'Enable or disable notifications',
            ),
            value: notifications,
            activeThumbColor: const Color(0xFF7357FF),
            onChanged: (value) {
              setState(() => notifications = value);
            },
          ),

          const Divider(indent: 18, endIndent: 18),

          const Padding(
            padding: EdgeInsets.all(18),
            child: Text(
              'SECURITY',
              style: TextStyle(
                color: Color(0xFF7357FF),
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),

          settingsTile(
            icon: Icons.lock_outline,
            title: 'Privacy & Security',
            subtitle: 'Manage your privacy',
            onTap: showPrivacy,
          ),

          const Divider(indent: 18, endIndent: 18),

          const Padding(
            padding: EdgeInsets.all(18),
            child: Text(
              'ABOUT',
              style: TextStyle(
                color: Color(0xFF7357FF),
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),

          settingsTile(
            icon: Icons.info_outline,
            title: 'About NEXCHAT',
            subtitle: 'Version 1.0.0',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'NEXCHAT',
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2026 NEXCHAT',
                children: const [
                  Text('Connect. Chat. Stay Together.'),
                ],
              );
            },
          ),

          settingsTile(
            icon: Icons.logout,
            title: 'Logout',
            subtitle: 'Sign out of your account',
            iconColor: Colors.red,
            onTap: logout,
          ),

          const SizedBox(height: 30),

          const Center(
            child: Text(
              'NEXCHAT • CONNECT WITH EVERYONE',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 11,
                letterSpacing: 1,
              ),
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }
}
