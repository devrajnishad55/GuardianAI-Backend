import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notifications = true;
  bool alarm = true;
  bool location = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            "Security Settings",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: notifications,
                  onChanged: (value) {
                    setState(() {
                      notifications = value;
                    });
                  },
                  title: const Text("Notifications"),
                  subtitle: const Text(
                    "Receive Guardian AI alerts",
                  ),
                  secondary: const Icon(
                    Icons.notifications_outlined,
                  ),
                ),

                const Divider(height: 1),

                SwitchListTile(
                  value: alarm,
                  onChanged: (value) {
                    setState(() {
                      alarm = value;
                    });
                  },
                  title: const Text("Intruder Alarm"),
                  subtitle: const Text(
                    "Play alarm when an intruder is detected",
                  ),
                  secondary: const Icon(
                    Icons.alarm,
                  ),
                ),

                const Divider(height: 1),

                SwitchListTile(
                  value: location,
                  onChanged: (value) {
                    setState(() {
                      location = value;
                    });
                  },
                  title: const Text("Location"),
                  subtitle: const Text(
                    "Include location in security alerts",
                  ),
                  secondary: const Icon(
                    Icons.location_on_outlined,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          const Text(
            "Application",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text("About Guardian AI"),
                  trailing: const Icon(
                    Icons.chevron_right,
                  ),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: "Guardian AI",
                      applicationVersion: "1.0.0",
                      applicationIcon: const Icon(
                        Icons.security,
                        size: 40,
                      ),
                      children: const [
                        Text(
                          "Guardian AI is a personal security and "
                          "intruder detection application.",
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}