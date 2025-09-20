import 'package:flutter/material.dart';
import 'user_config.dart';
// import 'package:intl/intl.dart';

class RoleSelector extends StatefulWidget {
  final VoidCallback onDone;
  const RoleSelector({super.key, required this.onDone});

  @override
  State<RoleSelector> createState() => _RoleSelectorState();
}

class _RoleSelectorState extends State<RoleSelector> {
  String _role = "user";
  final TextEditingController _nameController = TextEditingController();

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    await UserConfig.setRole(_role, name);
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Role")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Enter your name"),
            ),
            const SizedBox(height: 20),
            DropdownButton<String>(
              value: _role,
              items: const [
                DropdownMenuItem(value: "user", child: Text("Normal User")),
                DropdownMenuItem(value: "helper", child: Text("Helper / Gov")),
              ],
              onChanged: (v) => setState(() => _role = v!),
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _save, child: const Text("Continue")),
          ],
        ),
      ),
    );
  }
}
