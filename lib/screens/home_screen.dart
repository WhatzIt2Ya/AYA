import 'package:flutter/material.dart';
import '../services/status_service.dart';
import '../services/auth_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeScreen extends StatefulWidget {
  final String uid;
  const HomeScreen({super.key, required this.uid});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _statusService = StatusService();

  String? familyId;
  String? displayName;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final doc = await FirebaseFirestore.instance.collection("users").doc(widget.uid).get();
    familyId = doc.data()?["familyId"];
    displayName = doc.data()?["displayName"];
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (familyId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("AYA — Welcome $displayName"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService().signOut(),
          )
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _statusService.watchFamily(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final family = snap.data!;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  children: family.map((user) {
                    return ListTile(
                      leading: CircleAvatar(child: Text(user["displayName"][0])),
                      title: Text(user["displayName"]),
                      subtitle: Text("Status: ${user["status"]}"),
                      trailing: Icon(
                        Icons.circle,
                        color: user["status"] == "awake" ? Colors.green : Colors.grey,
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => _statusService.updateStatus(widget.uid, "awake"),
                child: const Text("I'm Awake"),
              ),
              ElevatedButton(
                onPressed: () => _statusService.updateStatus(widget.uid, "sleeping"),
                child: const Text("I'm Sleeping"),
              ),
              ElevatedButton(
                onPressed: () => _statusService.updateStatus(widget.uid, "offline"),
                child: const Text("Go Offline"),
              ),
              const SizedBox(height: 30),
            ],
          );
        },
      ),
    );
  }
}
