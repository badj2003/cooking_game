import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/main_menu/main_menu_screen.dart';

class LeaderBoardsPage extends StatefulWidget {
  final String username;
  final String role;

  const LeaderBoardsPage({
    super.key,
    required this.username,
    required this.role,
  });

  @override
  State<LeaderBoardsPage> createState() => _LeaderBoardsPageState();
}

class _LeaderBoardsPageState extends State<LeaderBoardsPage> {
  final firestore = FirebaseFirestore.instance;

  Future<void> _refresh() async {
    // Firestore stream auto-refreshes,
    // but this forces UI rebuild + re-fetch snapshot
    setState(() {});
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Leaderboards"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => MainMenuScreen(username: widget.username, role: widget.role),
            ),
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore
            .collection('users')
            .where('role', isEqualTo: 'user')
            .snapshots(),

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          // manual sort (avoids index issue if you want simpler setup)
          docs.sort((a, b) {
            return (b['currentRound'] ?? 0)
                .compareTo(a['currentRound'] ?? 0);
          });

          return Stack(
            children: [
              // BACKGROUND
              Positioned.fill(
                child: Image.asset(
                  "assets/images/MENU_BG.jpg",
                  fit: BoxFit.cover,
                ),
              ),
              // DARK OVERLAY
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.4),
                ),
              ),
              RefreshIndicator(
                onRefresh: _refresh,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data =
                    docs[index].data() as Map<String, dynamic>;

                    final username = data['username'] ?? 'Unknown';
                    final round = data['currentRound'] ?? 1;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(username[0].toUpperCase()),
                        ),
                        title: Text(username),
                        subtitle: Text("Current Round: $round"),
                        trailing: const Icon(
                          Icons.emoji_events,
                          color: Colors.orange,
                        ),
                      ),
                    );
                  },
                ),
              )
            ],
          );
        },
      ),
    );
  }
}