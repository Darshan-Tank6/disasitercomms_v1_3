// import 'package:flutter/material.dart';
// import 'mesh.dart';
// import 'package:permission_handler/permission_handler.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await initMesh();
//   runApp(const DisasterMeshApp());
// }

// Future<void> initMesh() async {
//   final statuses = await [
//     Permission.location,
//     Permission.bluetoothScan,
//     Permission.bluetoothConnect,
//     Permission.nearbyWifiDevices,
//   ].request();

//   if (statuses.values.every((s) => s.isGranted)) {
//     await Mesh.init();
//   } else {
//     debugPrint("❌ Missing required permissions for mesh networking");
//   }
// }

// void _sendSOS(String serviceType, double lat, double lng) async {
//   final role = await UserConfig.getRole();
//   final name = await UserConfig.getUserName();
//   final timestamp = DateTime.now().toIso8601String();

//   final msg = {
//     "id": UniqueKey().toString(),
//     "type": "sos",
//     "fromRole": role,
//     "userName": name,
//     "serviceType": serviceType,
//     "location": {"lat": lat, "lng": lng},
//     "timestamp": timestamp,
//   };

//   Mesh.sendStructured(msg);
// }

// class DisasterMeshApp extends StatefulWidget {
//   const DisasterMeshApp({super.key});

//   @override
//   State<DisasterMeshApp> createState() => _DisasterMeshAppState();
// }

// class _DisasterMeshAppState extends State<DisasterMeshApp> {
//   final List<String> _messages = [];
//   final TextEditingController _controller = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     Mesh.messages.listen((data) {
//       final sender = data["sender"] ?? "Peer";
//       final msg = data["msg"] ?? "";
//       setState(() {
//         _messages.add("$sender: $msg");
//       });
//     });
//   }

//   void _sendMessage() {
//     final text = _controller.text.trim();
//     if (text.isNotEmpty) {
//       Mesh.send(text);
//       setState(() {
//         _messages.add("Me: $text");
//       });
//       _controller.clear();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'DisasterMesh',
//       home: Scaffold(
//         appBar: AppBar(title: const Text("DisasterMesh Chat")),
//         body: Column(
//           children: [
//             Expanded(
//               child: ListView.builder(
//                 padding: const EdgeInsets.all(8),
//                 itemCount: _messages.length,
//                 itemBuilder: (context, index) {
//                   return ListTile(title: Text(_messages[index]));
//                 },
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: TextField(
//                       controller: _controller,
//                       decoration: const InputDecoration(
//                         border: OutlineInputBorder(),
//                         hintText: 'Enter message',
//                       ),
//                     ),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.send),
//                     onPressed: _sendMessage,
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:disastermesh/helper_home.dart';
import 'package:disastermesh/user_home.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'mesh.dart';
import 'user_config.dart';
import 'role_selector.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initMesh();
  runApp(const DisasterMeshApp());
}

Future<void> initMesh() async {
  final statuses = await [
    Permission.location,
    Permission.bluetoothScan,
    Permission.bluetoothConnect,
    Permission.nearbyWifiDevices,
  ].request();

  if (statuses.values.every((s) => s.isGranted)) {
    await Mesh.init();
  } else {
    debugPrint("❌ Missing required permissions for mesh networking");
  }
}

class DisasterMeshApp extends StatefulWidget {
  const DisasterMeshApp({super.key});

  @override
  State<DisasterMeshApp> createState() => _DisasterMeshAppState();
}

class _DisasterMeshAppState extends State<DisasterMeshApp> {
  bool _ready = false;
  String? _role;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    _role = await UserConfig.getRole();
    setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp(
      title: "DisasterMesh",
      home: _role == null
          ? RoleSelector(onDone: _loadRole)
          : (_role == "helper" ? const HelperHome() : const UserHome()),
    );
  }
}
