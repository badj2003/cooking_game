import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../main_menu_screen.dart';

class RoundSettingsPage extends StatefulWidget {
  final String username;
  final String role;
  const RoundSettingsPage({
    super.key,
    required this.username,
    required this.role,
  });

  @override
  State<RoundSettingsPage> createState() =>
      _RoundSettingsPageState();
}

class _RoundSettingsPageState
    extends State<RoundSettingsPage> {

  final firestore = FirebaseFirestore.instance;

  final roundCtrl = TextEditingController();
  final npcCtrl = TextEditingController();
  final earnedCtrl = TextEditingController();
  final unsatisfiedCtrl = TextEditingController();

  // CREATE / UPDATE
  Future<void> saveRound({String? docId}) async {

    final round = int.tryParse(roundCtrl.text) ?? 0;
    final npc = int.tryParse(npcCtrl.text) ?? 0;
    final earned = double.tryParse(earnedCtrl.text) ?? 0;
    final unsatisfied =
        int.tryParse(unsatisfiedCtrl.text) ?? 0;

    if (round == 0) return;

    await firestore
        .collection("roundRequirements")
        .doc(docId ?? "round_$round")
        .set({
      "round": round,
      "npcServed": npc,
      "totalEarned": earned,
      "unsatisfiedNpcCount": unsatisfied,
    });

    clearFields();
  }

  // DELETE
  Future<void> deleteRound(String docId) async {
    await firestore
        .collection("roundRequirements")
        .doc(docId)
        .delete();
  }

  // CLEAR INPUT
  void clearFields() {
    roundCtrl.clear();
    npcCtrl.clear();
    earnedCtrl.clear();
    unsatisfiedCtrl.clear();
  }

  // EDIT FILL
  void fillForm(Map<String, dynamic> data) {
    roundCtrl.text = data["round"].toString();
    npcCtrl.text = data["npcServed"].toString();
    earnedCtrl.text = data["totalEarned"].toString();
    unsatisfiedCtrl.text =
        data["unsatisfiedNpcCount"].toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Round Settings"),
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

      body: Column(
        children: [
          // INPUT FORM
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: roundCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Round",
                  ),
                ),
                TextField(
                  controller: npcCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "NPC Served",
                  ),
                ),
                TextField(
                  controller: earnedCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Total Earned",
                  ),
                ),
                TextField(
                  controller: unsatisfiedCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Unsatisfied NPC Count",
                  ),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => saveRound(),
                  child: const Text("Save / Update"),
                ),
              ],
            ),
          ),
          Divider(),
          // LIST FROM FIRESTORE
          Expanded(
            child: StreamBuilder(
              stream: firestore
                  .collection("roundRequirements")
                  .orderBy("round")
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final docs = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {

                    final data = docs[index].data();
                    final id = docs[index].id;

                    return Card(
                      child: ListTile(
                        title: Text(
                          "Round ${data["round"]}",
                        ),
                        subtitle: Text(
                          "NPC: ${data["npcServed"]} | "
                              "Earned: ${data["totalEarned"]} | "
                              "Unsatisfied: ${data["unsatisfiedNpcCount"]}",
                        ),

                        // EDIT
                        onTap: () {
                          fillForm(data);
                        },

                        // DELETE
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () =>
                              deleteRound(id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}