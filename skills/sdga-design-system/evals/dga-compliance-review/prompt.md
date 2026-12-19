---
tags: [sdga, compliance]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

We're submitting our app to DGA for the Platforms Code assessment next month. Can you review this screen and tell me what would fail and how to fix it?

```dart
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:url_launcher/url_launcher.dart';

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(title: const Text('Services')),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          const Text('Our services',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, fontFamily: 'Roboto')),
          const SizedBox(height: 10),
          Row(children: const [
            SDGATag(color: SDGATagColor.success, label: Text('Housing')),
            SizedBox(width: 6),
            SDGATag(color: SDGATagColor.error, label: Text('Finance')),
          ]),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/service/1'),
            child: const SDGACard(child: Text('Apply for housing support')),
          ),
          TextButton(
            onPressed: () => launchUrl(Uri.parse('https://www.my.gov.sa')),
            child: const Text('Visit the national portal'),
          ),
          Icon(Icons.home, size: 40, color: Colors.green),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B8354)),
            onPressed: () => showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Application form'),
                content: Column(children: List.generate(12, (i) => TextField(decoration: InputDecoration(labelText: 'Field $i')))),
              ),
            ),
            child: const Text('Apply'),
          ),
          ElevatedButton(
            onPressed: () => ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Saved!'))),
            child: const Text('Save draft'),
          ),
        ],
      ),
    );
  }
}
```

The app is Arabic and English, but right now all strings are English.
